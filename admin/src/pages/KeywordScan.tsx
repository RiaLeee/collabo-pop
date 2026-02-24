import { useState, useEffect } from 'react';
import { collection, addDoc, Timestamp } from 'firebase/firestore';
import { db } from '../lib/firebase';

interface ScanResult {
  keyword: string;
  brand: string;
  title: string;
  description: string;
  startDate: string;
  endDate: string;
  location: string;
  visitRequired: boolean;
  sourceUrl: string;
  imageUrl: string;
}

export default function KeywordScan() {
  const [keywords, setKeywords] = useState<string[]>(() => {
    const saved = localStorage.getItem('scan-keywords');
    return saved ? JSON.parse(saved) : [];
  });
  const [newKeyword, setNewKeyword] = useState('');
  const [scanning, setScanning] = useState(false);
  const [scanProgress, setScanProgress] = useState('');
  const [results, setResults] = useState<ScanResult[]>([]);
  const [registering, setRegistering] = useState<number | null>(null);

  useEffect(() => {
    localStorage.setItem('scan-keywords', JSON.stringify(keywords));
  }, [keywords]);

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

  const scanAll = async () => {
    const apiKey = import.meta.env.VITE_GEMINI_API_KEY;
    if (!apiKey) {
      alert('VITE_GEMINI_API_KEY 환경변수를 설정해주세요');
      return;
    }
    if (keywords.length === 0) {
      alert('스캔할 키워드를 등록해주세요');
      return;
    }

    setScanning(true);
    setResults([]);
    const allResults: ScanResult[] = [];

    for (const kw of keywords) {
      setScanProgress(`"${kw}" 검색 중...`);
      try {
        const res = await fetch(
          `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${apiKey}`,
          {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
              contents: [{
                parts: [{
                  text: `"${kw}" 관련 최신 브랜드 콜라보/팝업/한정판 이벤트 정보를 검색해줘.
현재 진행 중이거나 곧 시작하는 이벤트만 찾아줘.
각 이벤트를 아래 JSON 배열 형식으로 반환해줘 (JSON만 반환, 다른 텍스트 없이):
[{"brand":"브랜드명","title":"콜라보/이벤트 제목","description":"이벤트 설명 (2-3문장)","startDate":"YYYY-MM-DD","endDate":"YYYY-MM-DD","location":"장소/주소","visitRequired":true/false,"sourceUrl":"출처 URL","imageUrl":"대표 이미지 URL 또는 빈문자열"}]
없으면 빈 배열 [] 반환.`
                }]
              }],
              tools: [{ google_search: {} }]
            })
          }
        );
        const data = await res.json();
        const text = data.candidates?.[0]?.content?.parts?.[0]?.text || '';

        const arrayMatch = text.match(/\[[\s\S]*\]/);
        const objMatch = text.match(/\{[\s\S]*\}/);

        let parsed: any[] = [];
        if (arrayMatch) {
          try { parsed = JSON.parse(arrayMatch[0]); } catch { /* skip */ }
        } else if (objMatch) {
          try { parsed = [JSON.parse(objMatch[0])]; } catch { /* skip */ }
        }

        for (const item of parsed) {
          if (item.title) {
            allResults.push({ ...item, keyword: kw });
          }
        }
      } catch (e: any) {
        console.error(`Scan failed for "${kw}":`, e);
      }
    }

    setResults(allResults);
    setScanProgress('');
    setScanning(false);
  };

  const registerEvent = async (index: number) => {
    setRegistering(index);
    const r = results[index];
    try {
      await addDoc(collection(db, 'events'), {
        brand: r.brand || '',
        title: r.title || '',
        description: r.description || '',
        startDate: r.startDate ? Timestamp.fromDate(new Date(r.startDate)) : Timestamp.now(),
        endDate: r.endDate ? Timestamp.fromDate(new Date(r.endDate)) : Timestamp.now(),
        location: r.location || '',
        visitRequired: r.visitRequired || false,
        sourceUrl: r.sourceUrl || '',
        imageUrl: r.imageUrl || '',
        status: 'published',
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      });
      setResults(results.filter((_, i) => i !== index));
    } catch (e: any) {
      alert('등록 실패: ' + e.message);
    } finally {
      setRegistering(null);
    }
  };

  return (
    <div className="p-6 max-w-4xl mx-auto space-y-6">
      <h1 className="text-2xl font-bold">AI 자동 스캔</h1>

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
        {scanning ? scanProgress || '스캔 중...' : `전체 스캔 (${keywords.length}개 키워드)`}
      </button>

      {/* 결과 */}
      {results.length > 0 && (
        <div className="space-y-4">
          <h2 className="text-lg font-semibold">발견된 이벤트 ({results.length}건)</h2>
          {results.map((r, i) => (
            <div key={i} className="p-4 rounded-xl space-y-2" style={{ background: 'var(--card)' }}>
              <div className="flex justify-between items-start">
                <div>
                  <span className="text-xs px-2 py-0.5 rounded-full" style={{ background: 'var(--card-light)', color: 'var(--grey)' }}>
                    {r.keyword}
                  </span>
                  <h3 className="font-bold mt-1">{r.brand} — {r.title}</h3>
                </div>
                <div className="flex gap-2">
                  <button
                    onClick={() => setResults(results.filter((_, idx) => idx !== i))}
                    className="text-sm px-3 py-1 rounded"
                    style={{ color: 'var(--red)' }}
                  >
                    삭제
                  </button>
                  <button
                    onClick={() => registerEvent(i)}
                    disabled={registering === i}
                    className="text-sm px-3 py-1 rounded font-bold text-black"
                    style={{ background: 'var(--accent)' }}
                  >
                    {registering === i ? '등록 중...' : '등록'}
                  </button>
                </div>
              </div>
              <p className="text-sm" style={{ color: 'var(--grey-light)' }}>{r.description}</p>
              <div className="flex gap-4 text-xs flex-wrap" style={{ color: 'var(--grey)' }}>
                {r.startDate && <span>📅 {r.startDate} ~ {r.endDate}</span>}
                {r.location && <span>📍 {r.location}</span>}
                {r.sourceUrl && (
                  <a href={r.sourceUrl} target="_blank" rel="noopener noreferrer" style={{ color: 'var(--accent)' }}>
                    출처 →
                  </a>
                )}
              </div>
            </div>
          ))}
        </div>
      )}

      {!scanning && results.length === 0 && (
        <p className="text-center py-8" style={{ color: 'var(--grey)' }}>
          키워드를 등록하고 스캔 버튼을 눌러주세요
        </p>
      )}
    </div>
  );
}
