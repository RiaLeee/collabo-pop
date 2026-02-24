import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { collection, getDocs, orderBy, query, doc, deleteDoc, updateDoc } from 'firebase/firestore';
import { db } from '../lib/firebase';

interface EventItem {
  id: string;
  brand: string;
  title: string;
  status: string;
  startDate: Date;
  endDate: Date;
  endedAt?: Date;
  endReason?: string;
}

export default function EventArchive() {
  const [events, setEvents] = useState<EventItem[]>([]);

  const load = async () => {
    const snap = await getDocs(query(collection(db, 'events'), orderBy('createdAt', 'desc')));
    const sixMonthsAgo = new Date();
    sixMonthsAgo.setMonth(sixMonthsAgo.getMonth() - 6);

    const ended: EventItem[] = [];
    const now = new Date();
    now.setHours(0, 0, 0, 0);

    for (const d of snap.docs) {
      const data = d.data();

      // 종료일 지난 published 이벤트 자동으로 ended 처리
      if (data.status === 'published') {
        const endDate = data.endDate?.toDate?.();
        if (endDate && endDate < now) {
          await updateDoc(doc(db, 'events', d.id), { status: 'ended', endedAt: new Date(), endReason: 'expired' });
          data.status = 'ended';
        }
      }

      if (data.status !== 'ended') continue;

      // 종료 후 6개월 지난 이벤트 자동 삭제
      const endedAt = data.endedAt?.toDate() || data.endDate?.toDate();
      if (endedAt && endedAt < sixMonthsAgo) {
        await deleteDoc(doc(db, 'events', d.id));
        continue;
      }

      ended.push({
        id: d.id,
        brand: data.brand,
        title: data.title,
        status: data.status,
        startDate: data.startDate?.toDate(),
        endDate: data.endDate?.toDate(),
        endedAt: data.endedAt?.toDate(),
        endReason: data.endReason || 'expired',
      });
    }

    setEvents(ended);
  };

  useEffect(() => { load(); }, []);

  const deleteEvent = async (id: string) => {
    if (!confirm('정말 삭제하시겠습니까?')) return;
    await deleteDoc(doc(db, 'events', id));
    setEvents(prev => prev.filter(e => e.id !== id));
  };

  const fmt = (d?: Date) => d ? d.toLocaleDateString('ko-KR') : '-';

  const daysLeft = (ev: EventItem) => {
    const endedAt = ev.endedAt || ev.endDate;
    if (!endedAt) return '-';
    const deleteDate = new Date(endedAt);
    deleteDate.setMonth(deleteDate.getMonth() + 6);
    const diff = Math.ceil((deleteDate.getTime() - Date.now()) / (1000 * 60 * 60 * 24));
    return diff > 0 ? `${diff}일` : '삭제 예정';
  };

  return (
    <div className="p-6 space-y-4">
      <div className="flex justify-between items-center">
        <div className="flex items-center gap-3">
          <Link to="/events" className="text-sm" style={{ color: 'var(--grey)' }}>&larr; 돌아가기</Link>
          <h1 className="text-2xl font-bold">종료된 이벤트</h1>
        </div>
        <span className="text-sm" style={{ color: 'var(--grey)' }}>
          종료 후 6개월 보관 후 자동 삭제
        </span>
      </div>

      <div className="overflow-x-auto rounded-xl" style={{ background: 'var(--card)' }}>
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b" style={{ borderColor: 'var(--card-light)' }}>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>사유</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>브랜드</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>제목</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>시작일</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>종료일</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>남은 보관일</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>액션</th>
            </tr>
          </thead>
          <tbody>
            {events.map(ev => (
              <tr key={ev.id} className="border-b" style={{ borderColor: 'var(--card-light)' }}>
                <td className="p-3">
                  <span
                    className="text-xs font-bold px-2 py-1 rounded"
                    style={{
                      background: 'var(--bg)',
                      color: ev.endReason === 'soldout' ? 'var(--purple)' : 'var(--grey)',
                    }}
                  >
                    {ev.endReason === 'soldout' ? '품절' : ev.endReason === 'manual' ? '수동' : '기간종료'}
                  </span>
                </td>
                <td className="p-3">{ev.brand}</td>
                <td className="p-3">{ev.title}</td>
                <td className="p-3" style={{ color: 'var(--grey)' }}>{fmt(ev.startDate)}</td>
                <td className="p-3" style={{ color: 'var(--grey)' }}>{fmt(ev.endDate)}</td>
                <td className="p-3" style={{ color: 'var(--grey)' }}>{daysLeft(ev)}</td>
                <td className="p-3">
                  <button
                    onClick={() => deleteEvent(ev.id)}
                    className="text-xs px-2 py-1 rounded"
                    style={{ color: 'var(--pink)' }}
                  >
                    즉시 삭제
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {events.length === 0 && (
          <p className="text-center py-12" style={{ color: 'var(--grey)' }}>종료된 이벤트가 없습니다</p>
        )}
      </div>
    </div>
  );
}
