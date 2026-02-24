import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { collection, getDocs, orderBy, query, doc, updateDoc } from 'firebase/firestore';
import { db } from '../lib/firebase';

interface EventItem {
  id: string;
  brand: string;
  title: string;
  status: string;
  startDate: Date;
  endDate: Date;
}

export default function EventList() {
  const [events, setEvents] = useState<EventItem[]>([]);

  const load = async () => {
    const snap = await getDocs(query(collection(db, 'events'), orderBy('createdAt', 'desc')));
    setEvents(snap.docs.map(d => {
      const data = d.data();
      return {
        id: d.id,
        brand: data.brand,
        title: data.title,
        status: data.status,
        startDate: data.startDate?.toDate(),
        endDate: data.endDate?.toDate(),
      };
    }));
  };

  useEffect(() => { load(); }, []);

  const changeStatus = async (id: string, status: string) => {
    await updateDoc(doc(db, 'events', id), { status });
    load();
  };

  const statusColor = (s: string) => {
    if (s === 'published') return 'var(--accent)';
    if (s === 'ended') return 'var(--red)';
    return 'var(--grey)';
  };

  const fmt = (d?: Date) => d ? d.toLocaleDateString('ko-KR') : '-';

  return (
    <div className="p-6 space-y-4">
      <div className="flex justify-between items-center">
        <h1 className="text-2xl font-bold">이벤트 관리</h1>
        <Link
          to="/events/create"
          className="px-4 py-2 rounded-lg font-bold text-black"
          style={{ background: 'var(--accent)' }}
        >
          + 등록
        </Link>
      </div>

      <div className="overflow-x-auto rounded-xl" style={{ background: 'var(--card)' }}>
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b" style={{ borderColor: 'var(--card-light)' }}>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>상태</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>브랜드</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>제목</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>시작일</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>종료일</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>액션</th>
            </tr>
          </thead>
          <tbody>
            {events.map(ev => (
              <tr key={ev.id} className="border-b" style={{ borderColor: 'var(--card-light)' }}>
                <td className="p-3">
                  <span className="text-xs font-bold px-2 py-1 rounded" style={{ color: statusColor(ev.status), background: 'var(--bg)' }}>
                    {ev.status}
                  </span>
                </td>
                <td className="p-3">{ev.brand}</td>
                <td className="p-3">{ev.title}</td>
                <td className="p-3" style={{ color: 'var(--grey)' }}>{fmt(ev.startDate)}</td>
                <td className="p-3" style={{ color: 'var(--grey)' }}>{fmt(ev.endDate)}</td>
                <td className="p-3">
                  <div className="flex gap-2">
                    {ev.status === 'draft' && (
                      <button
                        onClick={() => changeStatus(ev.id, 'published')}
                        className="text-xs px-2 py-1 rounded"
                        style={{ background: 'var(--accent)', color: '#000' }}
                      >
                        발행
                      </button>
                    )}
                    {ev.status === 'published' && (
                      <button
                        onClick={() => changeStatus(ev.id, 'ended')}
                        className="text-xs px-2 py-1 rounded"
                        style={{ background: 'var(--card-light)', color: 'var(--red)' }}
                      >
                        종료
                      </button>
                    )}
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {events.length === 0 && (
          <p className="text-center py-12" style={{ color: 'var(--grey)' }}>등록된 이벤트가 없습니다</p>
        )}
      </div>
    </div>
  );
}
