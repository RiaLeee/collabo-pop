import { useEffect, useState } from 'react';
import { collection, getDocs, orderBy, query, doc, updateDoc } from 'firebase/firestore';
import { db } from '../lib/firebase';

interface Inquiry {
  id: string;
  email: string;
  title: string;
  body: string;
  replied: boolean;
  createdAt: Date;
}

export default function InquiryList() {
  const [inquiries, setInquiries] = useState<Inquiry[]>([]);

  const load = async () => {
    const snap = await getDocs(query(collection(db, 'inquiries'), orderBy('createdAt', 'desc')));
    setInquiries(snap.docs.map(d => {
      const data = d.data();
      return {
        id: d.id,
        email: data.email ?? '',
        title: data.title ?? '',
        body: data.body ?? '',
        replied: data.replied ?? false,
        createdAt: data.createdAt?.toDate?.() ?? new Date(),
      };
    }));
  };

  useEffect(() => { load(); }, []);

  const toggleReplied = async (id: string, current: boolean) => {
    await updateDoc(doc(db, 'inquiries', id), { replied: !current });
    load();
  };

  const fmt = (d: Date) => d.toLocaleDateString('ko-KR', { year: 'numeric', month: '2-digit', day: '2-digit' });

  const [expanded, setExpanded] = useState<string | null>(null);

  return (
    <div className="p-6 space-y-4">
      <div className="flex justify-between items-center">
        <h1 className="text-2xl font-bold">문의 관리</h1>
        <span className="text-sm" style={{ color: 'var(--grey)' }}>
          총 {inquiries.length}건 · 미답변 {inquiries.filter(i => !i.replied).length}건
        </span>
      </div>

      <div className="overflow-x-auto rounded-xl" style={{ background: 'var(--card)' }}>
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b" style={{ borderColor: 'var(--card-light)' }}>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>상태</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>이메일</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>제목</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>날짜</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>액션</th>
            </tr>
          </thead>
          <tbody>
            {inquiries.map(inq => (
              <tr key={inq.id}>
                <td className="p-3" colSpan={5} style={{ padding: 0 }}>
                  {/* 행 */}
                  <div
                    className="flex items-center cursor-pointer hover:opacity-80"
                    style={{ borderBottom: expanded === inq.id ? 'none' : '1px solid var(--card-light)' }}
                    onClick={() => setExpanded(expanded === inq.id ? null : inq.id)}
                  >
                    <div className="p-3" style={{ width: '80px' }}>
                      <span
                        className="text-xs font-bold px-2 py-1 rounded"
                        style={{
                          color: inq.replied ? 'var(--accent)' : 'var(--pink)',
                          background: 'var(--bg)',
                        }}
                      >
                        {inq.replied ? '완료' : '대기'}
                      </span>
                    </div>
                    <div className="p-3 flex-1" style={{ minWidth: '150px' }}>{inq.email}</div>
                    <div className="p-3 flex-1">{inq.title}</div>
                    <div className="p-3" style={{ color: 'var(--grey)', minWidth: '100px' }}>{fmt(inq.createdAt)}</div>
                    <div className="p-3" style={{ minWidth: '80px' }}>
                      <button
                        onClick={(e) => {
                          e.stopPropagation();
                          toggleReplied(inq.id, inq.replied);
                        }}
                        className="text-xs px-2 py-1 rounded"
                        style={{
                          background: inq.replied ? 'var(--card-light)' : 'var(--accent)',
                          color: inq.replied ? 'var(--grey)' : '#000',
                        }}
                      >
                        {inq.replied ? '되돌리기' : '답변완료'}
                      </button>
                    </div>
                  </div>
                  {/* 내용 펼침 */}
                  {expanded === inq.id && (
                    <div
                      className="px-6 pb-4 text-sm whitespace-pre-wrap"
                      style={{
                        color: 'var(--grey-light)',
                        background: 'var(--bg)',
                        margin: '0 12px 12px',
                        borderRadius: '8px',
                        padding: '16px',
                        borderBottom: '1px solid var(--card-light)',
                      }}
                    >
                      {inq.body}
                      <div className="mt-4">
                        <a
                          href={`mailto:${inq.email}?subject=Re: [CollaboPop] ${inq.title}`}
                          className="text-xs px-3 py-1.5 rounded font-bold"
                          style={{ background: 'var(--accent)', color: '#000', textDecoration: 'none' }}
                        >
                          이메일 답변하기
                        </a>
                      </div>
                    </div>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {inquiries.length === 0 && (
          <p className="text-center py-12" style={{ color: 'var(--grey)' }}>문의 내역이 없습니다</p>
        )}
      </div>
    </div>
  );
}
