import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { collection, addDoc, Timestamp } from 'firebase/firestore';
import { db } from '../lib/firebase';

interface EventForm {
  brand: string;
  title: string;
  description: string;
  startDate: string;
  endDate: string;
  location: string;
  visitRequired: boolean;
  sourceUrl: string;
  imageUrl: string;
  status: string;
}

const empty: EventForm = {
  brand: '', title: '', description: '', startDate: '', endDate: '',
  location: '', visitRequired: false, sourceUrl: '', imageUrl: '', status: 'draft',
};

export default function EventCreate() {
  const [form, setForm] = useState<EventForm>(empty);
  const [articleUrl, setArticleUrl] = useState('');
  const [analyzing, setAnalyzing] = useState(false);
  const [saving, setSaving] = useState(false);
  const nav = useNavigate();

  const set = (k: keyof EventForm, v: any) => setForm(f => ({ ...f, [k]: v }));

  const analyzeArticle = async () => {
    if (!articleUrl) return;
    setAnalyzing(true);
    try {
      const apiKey = import.meta.env.VITE_GEMINI_API_KEY;
      if (!apiKey) {
        alert('VITE_GEMINI_API_KEY 환경변수를 설정해주세요');
        return;
      }
      const res = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${apiKey}`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            contents: [{
              parts: [{
                text: `다음 URL의 브랜드 콜라보/팝업 이벤트 정보를 추출해서 JSON으로 반환해줘.\nURL: ${articleUrl}\n반환 형식 (JSON만 반환, 다른 텍스트 없이):\n{"brand":"브랜드명","title":"콜라보/이벤트명","description":"이벤트 설명 (2-3문장)","startDate":"YYYY-MM-DD","endDate":"YYYY-MM-DD","location":"위치/주소","visitRequired":true or false,"imageUrl":"대표 이미지 URL (있으면)"}`
              }]
            }]
          })
        }
      );
      const data = await res.json();
      const text = data.candidates?.[0]?.content?.parts?.[0]?.text || '';
      const jsonMatch = text.match(/\{[\s\S]*\}/);
      if (jsonMatch) {
        const parsed = JSON.parse(jsonMatch[0]);
        setForm(f => ({
          ...f,
          brand: parsed.brand || f.brand,
          title: parsed.title || f.title,
          description: parsed.description || f.description,
          startDate: parsed.startDate || f.startDate,
          endDate: parsed.endDate || f.endDate,
          location: parsed.location || f.location,
          visitRequired: parsed.visitRequired ?? f.visitRequired,
          imageUrl: parsed.imageUrl || f.imageUrl,
        }));
      } else {
        alert('AI 분석 결과를 파싱할 수 없습니다');
      }
    } catch (e: any) {
      alert('AI 분석 실패: ' + e.message);
    } finally {
      setAnalyzing(false);
    }
  };

  const save = async (status: string) => {
    setSaving(true);
    try {
      await addDoc(collection(db, 'events'), {
        ...form,
        status,
        startDate: Timestamp.fromDate(new Date(form.startDate)),
        endDate: Timestamp.fromDate(new Date(form.endDate)),
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      });
      nav('/events');
    } catch (e: any) {
      alert('저장 실패: ' + e.message);
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="p-6 max-w-2xl mx-auto space-y-6">
      <h1 className="text-2xl font-bold">이벤트 등록</h1>

      {/* AI 분석 */}
      <div className="p-4 rounded-xl space-y-3" style={{ background: 'var(--card)' }}>
        <label className="text-sm" style={{ color: 'var(--grey)' }}>기사 URL</label>
        <div className="flex gap-2">
          <input
            className="flex-1"
            placeholder="https://..."
            value={articleUrl}
            onChange={e => setArticleUrl(e.target.value)}
          />
          <button
            onClick={analyzeArticle}
            disabled={analyzing}
            className="px-4 py-2 rounded-lg font-bold text-black whitespace-nowrap"
            style={{ background: 'var(--accent)' }}
          >
            {analyzing ? '분석중...' : 'AI 분석'}
          </button>
        </div>
      </div>

      {/* 폼 */}
      <div className="space-y-4">
        <Field label="브랜드" value={form.brand} onChange={v => set('brand', v)} />
        <Field label="콜라보명" value={form.title} onChange={v => set('title', v)} />
        <Field label="설명" value={form.description} onChange={v => set('description', v)} textarea />
        <div className="grid grid-cols-2 gap-4">
          <Field label="시작일" value={form.startDate} onChange={v => set('startDate', v)} type="date" />
          <Field label="종료일" value={form.endDate} onChange={v => set('endDate', v)} type="date" />
        </div>
        <Field label="위치" value={form.location} onChange={v => set('location', v)} />
        <Field label="이미지 URL" value={form.imageUrl} onChange={v => set('imageUrl', v)} placeholder="https://..." />
        <Field label="출처 URL" value={form.sourceUrl} onChange={v => set('sourceUrl', v)} placeholder="https://..." />

        <label className="flex items-center gap-2 text-sm">
          <input
            type="checkbox"
            checked={form.visitRequired}
            onChange={e => set('visitRequired', e.target.checked)}
          />
          방문 필수
        </label>
      </div>

      {/* 버튼 */}
      <div className="flex gap-3 pt-4">
        <button
          onClick={() => save('draft')}
          disabled={saving}
          className="px-6 py-3 rounded-lg font-bold"
          style={{ background: 'var(--card-light)', color: 'var(--grey)' }}
        >
          임시저장
        </button>
        <button
          onClick={() => save('published')}
          disabled={saving}
          className="flex-1 py-3 rounded-lg font-bold text-black"
          style={{ background: 'var(--accent)' }}
        >
          {saving ? '저장 중...' : '등록'}
        </button>
      </div>
    </div>
  );
}

function Field({ label, value, onChange, type = 'text', textarea, placeholder }: {
  label: string; value: string; onChange: (v: string) => void;
  type?: string; textarea?: boolean; placeholder?: string;
}) {
  return (
    <div className="space-y-1">
      <label className="text-sm" style={{ color: 'var(--grey)' }}>{label}</label>
      {textarea ? (
        <textarea
          className="w-full min-h-[100px]"
          value={value}
          onChange={e => onChange(e.target.value)}
          placeholder={placeholder}
        />
      ) : (
        <input
          type={type}
          className="w-full"
          value={value}
          onChange={e => onChange(e.target.value)}
          placeholder={placeholder}
        />
      )}
    </div>
  );
}
