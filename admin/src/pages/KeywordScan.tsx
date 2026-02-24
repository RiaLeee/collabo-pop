import { useState, useEffect } from 'react';
import { collection, addDoc, getDocs, deleteDoc, doc, Timestamp } from 'firebase/firestore';
import { db } from '../lib/firebase';

type Confidence = 'confirmed' | 'estimated' | 'missing';

interface PendingEvent {
  id: string;
  brand: string;
  title: string;
  description: string;
  startDate: string;
  endDate: string;
  location: string;
  visitRequired: boolean;
  sourceUrl: string;
  imageUrl: string;
  keyword: string;
  confidence: Record<string, Confidence>;
  overallConfidence: 'high' | 'partial';
  scannedAt: any;
}

const REQUIRED_FIELDS = ['brand', 'title', 'startDate', 'endDate', 'location'] as const;

function calcOverall(item: any): 'high' | 'partial' {
  for (const f of REQUIRED_FIELDS) {
    if (item[`${f}Confidence`] !== 'confirmed') return 'partial';
  }
  if (!item.sourceUrl) return 'partial';
  return 'high';
}

const BADGE: Record<Confidence, { label: string; color: string }> = {
  confirmed: { label: '확인', color: '#C8FF00' },
  estimated: { label: '추정', color: '#A855F7' },
  missing:   { label: '없음', color: '#FF6B9D' },
};

export default function KeywordScan() {
  const [keywords, setKeywords] = useState<string[]>(() => {
    const saved = localStorage.getItem('scan-keywords');
    return saved ? JSON.parse(saved) : [];
  });
  const [newKeyword, setNewKeyword] = useState('');
  const [scanning, setScanning] = useState(false);
  const [scanStep, setScanStep] = useState(0);
  const [scanCurrentKw, setScanCurrentKw] = useState('');
  const [scanSummary, setScanSummary] = useState<{ auto: number; manual: number } | null>(null);
  const [scanError, setScanError] = useState('');

  const [pendingEvents, setPendingEvents] = useState<PendingEvent[]>([]);
  const [loadingPending, setLoadingPending] = useState(true);
  const [registering, setRegistering] = useState<string | null>(null);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [editForm, setEditForm] = useState<Partial<PendingEvent>>({});
  const [soldoutSet, setSoldoutSet] = useState<Set<string>>(new Set());

  useEffect(() => {
    localStorage.setItem('scan-keywords', JSON.stringify(keywords));
  }, [keywords]);

  useEffect(() => { loadPendingEvents(); }, []);

  const loadPendingEvents = async () => {
    setLoadingPending(true);
    try {
      const snap = await getDocs(collection(db, 'pendingEvents'));
      const items: PendingEvent[] = snap.docs.map(d => ({ id: d.id, ...d.data() } as PendingEvent));
      items.sort((a, b) => (b.scannedAt?.seconds || 0) - (a.scannedAt?.seconds || 0));
      setPendingEvents(items);
    } catch (e) {
      console.error('Failed to load pending events:', e);
    } finally {
      setLoadingPending(false);
    }
  };

  const addKeyword = () => {
    const trimmed = newKeyword.trim();
    if (trimmed && !keywords.includes(trimmed)) {
      setKeywords([...keywords, trimmed]);
      setNewKeyword('');
    }
  };

  const removeKeyword = (kw: string) => {
    setKeywords(keywords.filter(k => k !== kw));
  };

  const percent = keywords.length > 0 ? Math.round((scanStep / keywords.length) * 100) : 0;

  const scanAll = async () => {
    const apiKey = import.meta.env.VITE_GEMINI_API_KEY;
    if (!apiKey) { alert('VITE_GEMINI_API_KEY 환경변수를 설정해주세요'); return; }
    if (keywords.length === 0) { alert('스캔할 키워드를 등록해주세요'); return; }

    setScanning(true);
    setScanSummary(null);
    setScanError('');
    setScanStep(0);
    let autoCount = 0;
    let manualCount = 0;

    for (let i = 0; i < keywords.length; i++) {
      const kw = keywords[i];
      setScanStep(i);
      setScanCurrentKw(kw);
      console.log(`[SCAN ${i + 1}/${keywords.length}] "${kw}" 검색 시작`);

      try {
        const res = await fetch(
          `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${apiKey}`,
          {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
              contents: [{
                parts: [{
                  text: `"${kw}" 관련 최신 브랜드 콜라보/팝업/한정판 이벤트 정보를 검색해줘.
현재 진행 중이거나 곧 시작하는 이벤트만 찾아줘.
각 이벤트를 아래 JSON 배열 형식으로 반환해줘 (JSON만 반환, 다른 텍스트 없이):
[{"brand":"브랜드명","brandConfidence":"confirmed|estimated|missing","title":"이벤트 제목","titleConfidence":"confirmed|estimated|missing","description":"이벤트 설명 (2-3문장)","descriptionConfidence":"confirmed|estimated|missing","startDate":"YYYY-MM-DD","startDateConfidence":"confirmed|estimated|missing","endDate":"YYYY-MM-DD","endDateConfidence":"confirmed|estimated|missing","location":"장소/주소","locationConfidence":"confirmed|estimated|missing","visitRequired":true,"sourceUrl":"실제 기사/뉴스 원본 URL","imageUrl":"대표 이미지 URL 또는 빈문자열"}]

confidence 규칙:
- confirmed: 출처에서 명확히 확인된 정보
- estimated: 출처가 불명확하거나 추정한 정보
- missing: 찾을 수 없는 정보

중요: sourceUrl은 반드시 실제 접근 가능한 기사/뉴스 원본 URL이어야 합니다.
Google 내부 리다이렉트 URL(vertexaisearch.cloud.google.com)은 사용하지 마세요.
실제 언론사나 블로그의 원본 URL을 넣어주세요.

없으면 빈 배열 [] 반환.`
                }]
              }],
              tools: [{ google_search: {} }]
            })
          }
        );
        const data = await res.json();

        if (data.error) {
          const errMsg = data.error.message || 'API 오류';
          console.error(`[SCAN] ❌ "${kw}" API 에러:`, errMsg);
          setScanError(`"${kw}": ${errMsg}`);
          continue;
        }

        const text = data.candidates?.[0]?.content?.parts?.[0]?.text || '';
        console.log(`[SCAN] "${kw}" API 응답 수신`);

        // grounding metadata에서 실제 URL 추출
        const groundingChunks = data.candidates?.[0]?.groundingMetadata?.groundingChunks || [];
        const groundingUrls: string[] = groundingChunks
          .map((c: any) => c.web?.uri)
          .filter((u: string | undefined) => u && !u.includes('vertexaisearch.cloud.google.com'));
        console.log(`[SCAN] "${kw}" grounding URLs:`, groundingUrls);

        const clean = text.replace(/```json\n?/g, '').replace(/```\n?/g, '').trim();
        const arrayMatch = clean.match(/\[[\s\S]*\]/);
        const objMatch = clean.match(/\{[\s\S]*\}/);

        let parsed: any[] = [];
        if (arrayMatch) {
          try { parsed = JSON.parse(arrayMatch[0]); } catch { /* skip */ }
        } else if (objMatch) {
          try { parsed = [JSON.parse(objMatch[0])]; } catch { /* skip */ }
        }

        console.log(`[SCAN] "${kw}" → ${parsed.length}건 발견`);

        for (let idx = 0; idx < parsed.length; idx++) {
          const item = parsed[idx];
          if (!item.title) continue;

          // 2개월 이상 지난 이벤트 제외
          if (item.endDate) {
            const twoMonthsAgo = new Date();
            twoMonthsAgo.setMonth(twoMonthsAgo.getMonth() - 2);
            if (new Date(item.endDate) < twoMonthsAgo) {
              console.log(`[SCAN] ⏭️ 오래된 이벤트 제외: ${item.title} (종료일: ${item.endDate})`);
              continue;
            }
          }

          // sourceUrl이 없거나 Google 리다이렉트 URL이면 grounding URL로 대체
          if (!item.sourceUrl || item.sourceUrl.includes('vertexaisearch.cloud.google.com')) {
            item.sourceUrl = groundingUrls[idx] || groundingUrls[0] || '';
            console.log(`[SCAN] sourceUrl 대체 → ${item.sourceUrl}`);
          }

          const overall = calcOverall(item);
          const confidence: Record<string, Confidence> = {};
          for (const f of REQUIRED_FIELDS) {
            confidence[f] = item[`${f}Confidence`] || 'missing';
          }

          try {
            if (overall === 'high') {
              await addDoc(collection(db, 'events'), {
                brand: item.brand || '', title: item.title || '', description: item.description || '',
                startDate: item.startDate ? Timestamp.fromDate(new Date(item.startDate)) : Timestamp.now(),
                endDate: item.endDate ? Timestamp.fromDate(new Date(item.endDate)) : null,
                location: item.location || '', visitRequired: item.visitRequired || false,
                sourceUrl: item.sourceUrl || '', imageUrl: item.imageUrl || '',
                status: 'published', autoRegistered: true, keyword: kw,
                createdAt: Timestamp.now(), updatedAt: Timestamp.now(),
              });
              autoCount++;
              console.log(`[SCAN] ✅ 자동 등록: ${item.title}`);
            } else {
              await addDoc(collection(db, 'pendingEvents'), {
                brand: item.brand || '', title: item.title || '', description: item.description || '',
                startDate: item.startDate || '', endDate: item.endDate || '',
                location: item.location || '', visitRequired: item.visitRequired || false,
                sourceUrl: item.sourceUrl || '', imageUrl: item.imageUrl || '',
                keyword: kw, confidence, overallConfidence: overall, scannedAt: Timestamp.now(),
              });
              manualCount++;
              console.log(`[SCAN] ⚠️ 수동 검토: ${item.title}`);
            }
          } catch (writeErr: any) {
            console.error(`[SCAN] ❌ Firestore 쓰기 실패:`, writeErr);
            setScanError(`DB 쓰기 실패: ${writeErr.message}`);
          }
        }
      } catch (e: any) {
        console.error(`[SCAN] ❌ "${kw}" 실패:`, e);
        setScanError(`"${kw}" 스캔 실패: ${e.message}`);
      }
    }

    setScanStep(keywords.length);
    setScanCurrentKw('');
    setScanning(false);
    setScanSummary({ auto: autoCount, manual: manualCount });
    console.log(`[SCAN] 완료 — 자동 ${autoCount}건 / 수동 ${manualCount}건`);
    loadPendingEvents();
  };

  const startEdit = (pe: PendingEvent) => {
    setEditingId(pe.id);
    setEditForm({ brand: pe.brand, title: pe.title, description: pe.description, startDate: pe.startDate, endDate: pe.endDate, location: pe.location, sourceUrl: pe.sourceUrl, imageUrl: pe.imageUrl });
  };

  const cancelEdit = () => {
    setEditingId(null);
    setEditForm({});
  };

  const toggleSoldout = (id: string) => {
    setSoldoutSet(prev => {
      const next = new Set(prev);
      if (next.has(id)) next.delete(id); else next.add(id);
      return next;
    });
  };

  const approveEvent = async (pe: PendingEvent) => {
    setRegistering(pe.id);
    const data = editingId === pe.id ? { ...pe, ...editForm } : pe;
    const isSoldout = soldoutSet.has(pe.id);
    try {
      await addDoc(collection(db, 'events'), {
        brand: data.brand || '', title: data.title || '', description: data.description || '',
        startDate: data.startDate ? Timestamp.fromDate(new Date(data.startDate)) : Timestamp.now(),
        endDate: data.endDate ? Timestamp.fromDate(new Date(data.endDate)) : null,
        location: data.location || '', visitRequired: data.visitRequired || false,
        sourceUrl: data.sourceUrl || '', imageUrl: data.imageUrl || '',
        status: 'published', keyword: pe.keyword,
        ...(isSoldout ? { endCondition: 'soldout' } : {}),
        createdAt: Timestamp.now(), updatedAt: Timestamp.now(),
      });
      await deleteDoc(doc(db, 'pendingEvents', pe.id));
      setPendingEvents(prev => prev.filter(p => p.id !== pe.id));
      setSoldoutSet(prev => { const next = new Set(prev); next.delete(pe.id); return next; });
      setEditingId(null);
      setEditForm({});
    } catch (e: any) {
      alert('등록 실패: ' + e.message);
    } finally {
      setRegistering(null);
    }
  };

  const rejectEvent = async (pe: PendingEvent) => {
    try {
      await deleteDoc(doc(db, 'pendingEvents', pe.id));
      setPendingEvents(prev => prev.filter(p => p.id !== pe.id));
    } catch (e: any) {
      alert('삭제 실패: ' + e.message);
    }
  };

  return (
    <div className="p-6 max-w-4xl mx-auto space-y-6">
      <h1 className="text-2xl font-bold">AI 자동 스캔</h1>
      <p className="text-xs" style={{ color: 'var(--grey)' }}>2개월 이상 지난 이벤트는 스캔 제외 필터가 적용됩니다</p>

      {/* 키워드 관리 */}
      <div className="p-4 rounded-xl space-y-3" style={{ background: 'var(--card)' }}>
        <label className="text-sm font-semibold">모니터링 키워드</label>
        <div className="flex gap-2">
          <input
            className="flex-1"
            placeholder="예: 나이키 팝업, 스타벅스 콜라보"
            value={newKeyword}
            onChange={e => setNewKeyword(e.target.value)}
            onKeyDown={e => e.key === 'Enter' && addKeyword()}
          />
          <button
            onClick={addKeyword}
            className="px-4 py-2 rounded-lg font-bold text-black whitespace-nowrap"
            style={{ background: 'var(--accent)' }}
          >
            추가
          </button>
        </div>
        <div className="flex flex-wrap gap-2">
          {keywords.map(kw => (
            <span
              key={kw}
              className="flex items-center gap-1 px-3 py-1 rounded-full text-sm"
              style={{ background: 'var(--card-light)' }}
            >
              {kw}
              <button onClick={() => removeKeyword(kw)} className="ml-1 opacity-50 hover:opacity-100">x</button>
            </span>
          ))}
          {keywords.length === 0 && (
            <p className="text-sm" style={{ color: 'var(--grey)' }}>등록된 키워드가 없습니다</p>
          )}
        </div>
      </div>

      {/* 스캔 버튼 */}
      <button
        onClick={scanAll}
        disabled={scanning || keywords.length === 0}
        className="w-full py-3 rounded-lg font-bold"
        style={{
          background: scanning ? 'var(--card-light)' : 'var(--accent)',
          color: scanning ? 'var(--grey)' : '#000',
        }}
      >
        {scanning
          ? `스캔 중... (${scanStep + 1}/${keywords.length})`
          : `전체 스캔 (${keywords.length}개 키워드)`}
      </button>

      {/* 프로그래스바 */}
      {scanning && (
        <div className="space-y-2">
          <div className="w-full h-2 rounded-full overflow-hidden" style={{ background: 'var(--card-light)' }}>
            <div
              className="h-full rounded-full"
              style={{
                width: `${percent}%`,
                background: 'var(--accent)',
                transition: 'width 0.5s ease',
              }}
            />
          </div>
          <div className="flex justify-between text-xs" style={{ color: 'var(--grey)' }}>
            <span>"{scanCurrentKw}" 검색 중...</span>
            <span>{percent}%</span>
          </div>
        </div>
      )}

      {/* 에러 표시 */}
      {scanError && (
        <div className="p-3 rounded-xl text-sm" style={{ background: '#2d1225', color: '#FF6B9D' }}>
          {scanError}
        </div>
      )}

      {/* 스캔 결과 요약 */}
      {scanSummary && (
        <div className="p-4 rounded-xl space-y-1" style={{ background: 'var(--card)' }}>
          <h3 className="font-semibold">스캔 완료</h3>
          <p className="text-sm">
            <span style={{ color: '#C8FF00' }}>자동 등록: {scanSummary.auto}건</span>
            {' / '}
            <span style={{ color: '#A855F7' }}>수동 검토 필요: {scanSummary.manual}건</span>
          </p>
        </div>
      )}

      {/* 등록 대기 이벤트 */}
      <div className="space-y-4">
        <h2 className="text-lg font-semibold">
          등록 대기 ({pendingEvents.length}건)
        </h2>

        {loadingPending && (
          <p className="text-sm" style={{ color: 'var(--grey)' }}>로딩 중...</p>
        )}

        {!loadingPending && pendingEvents.length === 0 && (
          <p className="text-center py-6" style={{ color: 'var(--grey)' }}>
            대기 중인 이벤트가 없습니다
          </p>
        )}

        {pendingEvents.map(pe => {
          const isEditing = editingId === pe.id;
          const FIELD_LABELS: Record<string, string> = {
            brand: '브랜드', title: '제목', startDate: '시작일',
            endDate: '종료일', location: '장소',
          };

          return (
            <div key={pe.id} className="p-4 rounded-xl space-y-3" style={{ background: 'var(--card)' }}>
              {/* Header */}
              <div className="flex justify-between items-start">
                <div>
                  <span className="text-xs px-2 py-0.5 rounded-full" style={{ background: 'var(--card-light)', color: 'var(--grey)' }}>
                    {pe.keyword}
                  </span>
                  {!isEditing && <h3 className="font-bold mt-1">{pe.brand} — {pe.title}</h3>}
                </div>
                <div className="flex gap-2">
                  {isEditing ? (
                    <button onClick={cancelEdit} className="text-sm px-3 py-1 rounded" style={{ color: 'var(--grey)' }}>취소</button>
                  ) : (
                    <button onClick={() => startEdit(pe)} className="text-sm px-3 py-1 rounded" style={{ color: 'var(--accent)' }}>수정</button>
                  )}
                  <button onClick={() => rejectEvent(pe)} className="text-sm px-3 py-1 rounded" style={{ color: 'var(--pink)' }}>삭제</button>
                  <button
                    onClick={() => approveEvent(pe)}
                    disabled={registering === pe.id}
                    className="text-sm px-3 py-1 rounded font-bold text-black"
                    style={{ background: 'var(--accent)' }}
                  >
                    {registering === pe.id ? '등록 중...' : '승인'}
                  </button>
                </div>
              </div>

              {/* Edit mode */}
              {isEditing ? (
                <div className="space-y-2">
                  {(['brand', 'title', 'description', 'startDate', 'endDate', 'location', 'sourceUrl', 'imageUrl'] as const).map(field => {
                    const conf = pe.confidence?.[field] as Confidence | undefined;
                    const badge = conf ? BADGE[conf] : null;
                    const isWarn = conf && conf !== 'confirmed';
                    return (
                      <div key={field} className="space-y-1">
                        <label className="text-xs flex items-center gap-2" style={{ color: 'var(--grey)' }}>
                          {FIELD_LABELS[field] || field}
                          {badge && isWarn && (
                            <span className="px-1.5 py-0.5 rounded-full" style={{ border: `1px solid ${badge.color}`, color: badge.color, fontSize: '10px' }}>
                              {badge.label}
                            </span>
                          )}
                        </label>
                        {field === 'description' ? (
                          <textarea
                            className="w-full text-sm min-h-[60px]"
                            value={(editForm as any)[field] ?? ''}
                            onChange={e => setEditForm(f => ({ ...f, [field]: e.target.value }))}
                            style={isWarn ? { borderColor: badge!.color } : {}}
                          />
                        ) : (
                          <input
                            type={field.includes('Date') ? 'date' : 'text'}
                            className="w-full text-sm"
                            value={(editForm as any)[field] ?? ''}
                            onChange={e => setEditForm(f => ({ ...f, [field]: e.target.value }))}
                            style={isWarn ? { borderColor: badge!.color } : {}}
                          />
                        )}
                        {field === 'endDate' && (
                          <button
                            type="button"
                            onClick={() => toggleSoldout(pe.id)}
                            className="mt-1 px-3 py-1 rounded-full text-xs font-bold"
                            style={{
                              border: `1.5px solid ${soldoutSet.has(pe.id) ? 'var(--purple)' : 'var(--card-light)'}`,
                              color: soldoutSet.has(pe.id) ? 'var(--purple)' : 'var(--grey)',
                              background: soldoutSet.has(pe.id) ? 'rgba(168,85,247,0.1)' : 'transparent',
                            }}
                          >
                            품절 시 종료
                          </button>
                        )}
                      </div>
                    );
                  })}
                </div>
              ) : (
                <>
                  <p className="text-sm" style={{ color: 'var(--grey-light)' }}>{pe.description}</p>
                  <div className="flex gap-4 text-xs flex-wrap items-center" style={{ color: 'var(--grey)' }}>
                    {pe.startDate && <span>📅 {pe.startDate} ~ {pe.endDate || '미정'}</span>}
                    {!pe.endDate && (
                      <button
                        onClick={() => toggleSoldout(pe.id)}
                        className="px-2 py-0.5 rounded-full text-xs font-bold"
                        style={{
                          border: `1.5px solid ${soldoutSet.has(pe.id) ? 'var(--purple)' : 'var(--card-light)'}`,
                          color: soldoutSet.has(pe.id) ? 'var(--purple)' : 'var(--grey)',
                          background: soldoutSet.has(pe.id) ? 'rgba(168,85,247,0.1)' : 'transparent',
                        }}
                      >
                        품절 시 종료
                      </button>
                    )}
                    {pe.location && <span>📍 {pe.location}</span>}
                    {pe.sourceUrl && (
                      <a href={pe.sourceUrl} target="_blank" rel="noopener noreferrer" style={{ color: 'var(--accent)' }}>출처 →</a>
                    )}
                  </div>
                  {pe.confidence && (
                    <div className="flex gap-2 flex-wrap">
                      {REQUIRED_FIELDS.map(field => {
                        const conf = pe.confidence[field] || 'missing';
                        const b = BADGE[conf as Confidence] || BADGE.missing;
                        return (
                          <span key={field} className="text-xs px-2 py-0.5 rounded-full" style={{ border: `1px solid ${b.color}`, color: b.color }}>
                            {FIELD_LABELS[field] || field}: {b.label}
                          </span>
                        );
                      })}
                    </div>
                  )}
                </>
              )}
            </div>
          );
        })}
      </div>
    </div>
  );
}
