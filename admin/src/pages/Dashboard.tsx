import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { collection, query, where, getDocs, doc, updateDoc } from 'firebase/firestore';
import { db } from '../lib/firebase';

interface Stats {
  total: number;
  ongoing: number;
  upcoming: number;
  ended: number;
  pending: number;
  soldoutEvents: number;
  totalInquiries: number;
  unansweredInquiries: number;
  totalUsers: number;
  premiumUsers: number;
}

export default function Dashboard() {
  const [stats, setStats] = useState<Stats>({
    total: 0, ongoing: 0, upcoming: 0, ended: 0,
    pending: 0, soldoutEvents: 0, totalInquiries: 0, unansweredInquiries: 0, totalUsers: 0, premiumUsers: 0,
  });

  useEffect(() => {
    (async () => {
      const evCol = collection(db, 'events');
      const pendingCol = collection(db, 'pendingEvents');
      const inqCol = collection(db, 'inquiries');

      const userCol = collection(db, 'users');

      const [allSnap, pendingSnap, allInqSnap, unansweredSnap, userSnap] = await Promise.all([
        getDocs(evCol),
        getDocs(pendingCol),
        getDocs(inqCol),
        getDocs(query(inqCol, where('replied', '==', false))),
        getDocs(userCol),
      ]);

      const now = new Date();
      const today = new Date();
      today.setHours(0, 0, 0, 0);
      let ongoing = 0, upcoming = 0, ended = 0, soldoutEvents = 0;

      for (const d of allSnap.docs) {
        const data = d.data();
        let status = data.status;
        const start = data.startDate?.toDate?.();
        const end = data.endDate?.toDate?.();

        // 종료일 지난 published 이벤트 자동으로 ended 처리
        if (status === 'published' && end && end < today) {
          await updateDoc(doc(db, 'events', d.id), { status: 'ended', endedAt: new Date(), endReason: 'expired' });
          status = 'ended';
        }

        if (status === 'ended') { ended++; continue; }
        if (status === 'draft') continue;
        if (status === 'published') {
          if (data.endCondition === 'soldout') soldoutEvents++;
          if (start && start > now) upcoming++;
          else ongoing++;
        }
      }

      let premiumUsers = 0;
      for (const u of userSnap.docs) {
        if (u.data().isPremium === true) premiumUsers++;
      }

      setStats({
        total: allSnap.size,
        ongoing, upcoming, ended,
        pending: pendingSnap.size, soldoutEvents,
        totalInquiries: allInqSnap.size,
        unansweredInquiries: unansweredSnap.size,
        totalUsers: userSnap.size, premiumUsers,
      });
    })();
  }, []);

  return (
    <div className="p-6 space-y-6">
      <div className="flex justify-between items-center">
        <div>
          <h1 className="text-2xl font-bold">대시보드</h1>
          <p className="text-xs mt-1" style={{ color: 'var(--grey)' }}>
            <span style={{ color: 'var(--accent)' }}>●</span> Total &nbsp;
            <span style={{ color: 'var(--pink)' }}>●</span> 관리자 수동 액션 필요 &nbsp;
            <span style={{ color: 'var(--grey)' }}>●</span> 참고
          </p>
        </div>
        <Link
          to="/events/create"
          className="px-4 py-2 rounded-lg font-bold text-black"
          style={{ background: 'var(--accent)' }}
        >
          + 이벤트 등록
        </Link>
      </div>

      {/* 이벤트 */}
      <div>
        <h2 className="text-sm font-semibold mb-3" style={{ color: 'var(--grey)' }}>이벤트</h2>
        <div className="grid grid-cols-3 gap-3 mb-3">
          <StatCard label="활성 이벤트" value={stats.ongoing + stats.upcoming} color="var(--accent)" link="/events" />
          <StatCard label="진행중" value={stats.ongoing} color="var(--grey)" />
          <StatCard label="진행 예정" value={stats.upcoming} color="var(--grey)" />
        </div>
        <div className="grid grid-cols-3 gap-3 mb-3">
          <StatCard label="총 이벤트" value={stats.total} color="var(--accent)" />
          <StatCard label="종료" value={stats.ended} color="var(--grey)" link="/events/ended" />
          <StatCard label="대기 등록" value={stats.pending} color="var(--pink)" link="/scan" />
        </div>
        <div className="grid grid-cols-3 gap-3">
          <StatCard label="품절 시 종료" value={stats.soldoutEvents} color="var(--pink)" link="/events" />
        </div>
      </div>

      {/* 문의 */}
      <div>
        <h2 className="text-sm font-semibold mb-3" style={{ color: 'var(--grey)' }}>문의</h2>
        <div className="grid grid-cols-3 gap-3">
          <StatCard label="총 문의" value={stats.totalInquiries} color="var(--accent)" link="/inquiries" />
          <StatCard label="미답변" value={stats.unansweredInquiries} color="var(--pink)" link="/inquiries" />
          <StatCard label="답변 완료" value={stats.totalInquiries - stats.unansweredInquiries} color="var(--grey)" link="/inquiries" />
        </div>
      </div>

      {/* 회원 */}
      <div>
        <h2 className="text-sm font-semibold mb-3" style={{ color: 'var(--grey)' }}>회원</h2>
        <div className="grid grid-cols-3 gap-3">
          <StatCard label="총 회원" value={stats.totalUsers} color="var(--accent)" link="/users" />
          <StatCard label="프리미엄" value={stats.premiumUsers} color="var(--grey)" link="/users" />
          <StatCard label="일반 회원" value={stats.totalUsers - stats.premiumUsers} color="var(--grey)" link="/users" />
        </div>
      </div>

      {/* 바로가기 */}
      <div className="flex gap-6">
        <Link to="/events" className="block text-sm" style={{ color: 'var(--grey)' }}>
          이벤트 관리 →
        </Link>
        <Link to="/inquiries" className="block text-sm" style={{ color: 'var(--grey)' }}>
          문의 관리 →
        </Link>
        <Link to="/users" className="block text-sm" style={{ color: 'var(--grey)' }}>
          회원 관리 →
        </Link>
        <Link to="/scan" className="block text-sm" style={{ color: 'var(--accent)' }}>
          AI 자동 스캔 →
        </Link>
      </div>
    </div>
  );
}

function StatCard({ label, value, color, link }: {
  label: string; value: number; color?: string; link?: string;
}) {
  const inner = (
    <div className="p-4 rounded-xl" style={{ background: 'var(--card)' }}>
      <p className="text-xs" style={{ color: 'var(--grey)' }}>{label}</p>
      <p className="text-2xl font-bold mt-1" style={{ color: color || '#fff' }}>
        {value}
      </p>
    </div>
  );

  if (link) return <Link to={link} style={{ textDecoration: 'none' }}>{inner}</Link>;
  return inner;
}
