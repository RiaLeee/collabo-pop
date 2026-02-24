import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { collection, query, where, getDocs } from 'firebase/firestore';
import { db } from '../lib/firebase';

export default function Dashboard() {
  const [stats, setStats] = useState({ published: 0, draft: 0, ending: 0, pendingInquiries: 0 });

  useEffect(() => {
    (async () => {
      const col = collection(db, 'events');
      const inqCol = collection(db, 'inquiries');
      const [pub, draft, pendingInq] = await Promise.all([
        getDocs(query(col, where('status', '==', 'published'))),
        getDocs(query(col, where('status', '==', 'draft'))),
        getDocs(query(inqCol, where('replied', '==', false))),
      ]);
      const now = new Date();
      const twoDaysLater = new Date(now.getTime() + 2 * 86400000);
      const ending = pub.docs.filter(d => {
        const end = d.data().endDate?.toDate?.();
        return end && end <= twoDaysLater && end >= now;
      }).length;

      setStats({ published: pub.size, draft: draft.size, ending, pendingInquiries: pendingInq.size });
    })();
  }, []);

  return (
    <div className="p-6 space-y-6">
      <div className="flex justify-between items-center">
        <h1 className="text-2xl font-bold">대시보드</h1>
        <Link
          to="/events/create"
          className="px-4 py-2 rounded-lg font-bold text-black"
          style={{ background: 'var(--accent)' }}
        >
          + 이벤트 등록
        </Link>
      </div>

      <div className="grid grid-cols-4 gap-4">
        <StatCard label="진행중" value={stats.published} />
        <StatCard label="임시저장" value={stats.draft} />
        <StatCard label="종료 임박" value={stats.ending} accent />
        <StatCard label="미답변 문의" value={stats.pendingInquiries} accent />
      </div>

      <div className="flex gap-6">
        <Link to="/events" className="block text-sm" style={{ color: 'var(--grey)' }}>
          이벤트 관리 목록 →
        </Link>
        <Link to="/inquiries" className="block text-sm" style={{ color: 'var(--grey)' }}>
          문의 관리 →
        </Link>
        <Link to="/scan" className="block text-sm" style={{ color: 'var(--accent)' }}>
          AI 자동 스캔 →
        </Link>
      </div>
    </div>
  );
}

function StatCard({ label, value, accent }: { label: string; value: number; accent?: boolean }) {
  return (
    <div className="p-5 rounded-xl" style={{ background: 'var(--card)' }}>
      <p className="text-sm" style={{ color: 'var(--grey)' }}>{label}</p>
      <p className="text-3xl font-bold mt-1" style={{ color: accent ? 'var(--red)' : '#fff' }}>
        {value}
      </p>
    </div>
  );
}
