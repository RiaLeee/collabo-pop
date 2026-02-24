import { useEffect, useState } from 'react';
import { collection, getDocs, doc, updateDoc, deleteDoc, orderBy, query } from 'firebase/firestore';
import { db } from '../lib/firebase';

interface UserItem {
  id: string;
  email: string;
  createdAt: Date;
  savedCount: number;
  premium: boolean;
}

export default function UserList() {
  const [users, setUsers] = useState<UserItem[]>([]);
  const [search, setSearch] = useState('');
  const [expanded, setExpanded] = useState<string | null>(null);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [editEmail, setEditEmail] = useState('');

  const load = async () => {
    const snap = await getDocs(query(collection(db, 'users'), orderBy('createdAt', 'desc')));
    const items: UserItem[] = [];

    for (const d of snap.docs) {
      const data = d.data();
      const savedSnap = await getDocs(collection(db, 'users', d.id, 'saved'));
      items.push({
        id: d.id,
        email: data.email ?? '',
        createdAt: data.createdAt?.toDate?.() ?? new Date(),
        savedCount: savedSnap.size,
        premium: data.isPremium === true,
      });
    }

    setUsers(items);
  };

  useEffect(() => { load(); }, []);

  const filtered = users.filter(u =>
    u.email.toLowerCase().includes(search.toLowerCase()) ||
    u.id.toLowerCase().includes(search.toLowerCase())
  );

  const startEdit = (u: UserItem) => {
    setEditingId(u.id);
    setEditEmail(u.email);
  };

  const saveEdit = async (id: string) => {
    await updateDoc(doc(db, 'users', id), { email: editEmail });
    setEditingId(null);
    load();
  };

  const togglePremium = async (u: UserItem) => {
    await updateDoc(doc(db, 'users', u.id), { isPremium: !u.premium });
    setUsers(prev => prev.map(x => x.id === u.id ? { ...x, premium: !x.premium } : x));
  };

  const deleteUser = async (id: string) => {
    if (!confirm('정말 이 회원을 삭제하시겠습니까?\n저장된 이벤트 데이터도 함께 삭제됩니다.')) return;
    // saved 서브컬렉션 삭제
    const savedSnap = await getDocs(collection(db, 'users', id, 'saved'));
    for (const d of savedSnap.docs) {
      await deleteDoc(doc(db, 'users', id, 'saved', d.id));
    }
    // notifications 서브컬렉션 삭제
    const notiSnap = await getDocs(collection(db, 'users', id, 'notifications'));
    for (const d of notiSnap.docs) {
      await deleteDoc(doc(db, 'users', id, 'notifications', d.id));
    }
    // 유저 문서 삭제
    await deleteDoc(doc(db, 'users', id));
    setUsers(prev => prev.filter(u => u.id !== id));
  };

  const fmt = (d: Date) => d.toLocaleDateString('ko-KR', { year: 'numeric', month: '2-digit', day: '2-digit' });

  return (
    <div className="p-6 space-y-4">
      <div className="flex justify-between items-center">
        <h1 className="text-2xl font-bold">회원 관리</h1>
        <span className="text-sm" style={{ color: 'var(--grey)' }}>
          총 {users.length}명
        </span>
      </div>

      {/* 검색 */}
      <input
        placeholder="이메일 또는 UID 검색"
        value={search}
        onChange={e => setSearch(e.target.value)}
        className="w-full px-4 py-2 rounded-lg text-sm"
        style={{ background: 'var(--card)', border: '1px solid var(--card-light)' }}
      />

      <div className="overflow-x-auto rounded-xl" style={{ background: 'var(--card)' }}>
        <table className="w-full text-sm" style={{ tableLayout: 'fixed' }}>
          <colgroup>
            <col style={{ width: '28%' }} />
            <col style={{ width: '15%' }} />
            <col style={{ width: '15%' }} />
            <col style={{ width: '12%' }} />
            <col style={{ width: '12%' }} />
            <col style={{ width: '18%' }} />
          </colgroup>
          <thead>
            <tr className="border-b" style={{ borderColor: 'var(--card-light)' }}>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>이메일</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>UID</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>가입일</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>저장 이벤트</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>프리미엄</th>
              <th className="text-left p-3" style={{ color: 'var(--grey)' }}>액션</th>
            </tr>
          </thead>
          <tbody>
            {filtered.map(u => (
              <>
                <tr
                  key={u.id}
                  className="cursor-pointer hover:opacity-80"
                  style={{ borderBottom: expanded === u.id ? 'none' : '1px solid var(--card-light)' }}
                  onClick={() => setExpanded(expanded === u.id ? null : u.id)}
                >
                  <td className="p-3" style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                    {u.email || <span style={{ color: 'var(--grey)' }}>익명 사용자</span>}
                  </td>
                  <td className="p-3" style={{ color: 'var(--grey)', fontSize: '11px', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                    {u.id.slice(0, 12)}...
                  </td>
                  <td className="p-3" style={{ color: 'var(--grey)' }}>{fmt(u.createdAt)}</td>
                  <td className="p-3">
                    <span style={{ color: u.savedCount > 0 ? 'var(--accent)' : 'var(--grey)' }}>
                      {u.savedCount}
                    </span>
                  </td>
                  <td className="p-3" onClick={e => e.stopPropagation()}>
                    <button
                      onClick={() => togglePremium(u)}
                      className="text-xs px-2 py-1 rounded font-bold"
                      style={{
                        background: u.premium ? 'var(--accent)' : 'var(--card-light)',
                        color: u.premium ? '#000' : 'var(--grey)',
                      }}
                    >
                      {u.premium ? 'PRO' : '일반'}
                    </button>
                  </td>
                  <td className="p-3" onClick={e => e.stopPropagation()}>
                    <div className="flex gap-2">
                      <button
                        onClick={() => startEdit(u)}
                        className="text-xs px-2 py-1 rounded"
                        style={{ color: 'var(--accent)' }}
                      >
                        수정
                      </button>
                      <button
                        onClick={() => deleteUser(u.id)}
                        className="text-xs px-2 py-1 rounded"
                        style={{ color: 'var(--pink)' }}
                      >
                        삭제
                      </button>
                    </div>
                  </td>
                </tr>
                {expanded === u.id && (
                  <tr key={`${u.id}-detail`}>
                    <td colSpan={6} style={{ padding: 0 }}>
                      <div
                        className="text-sm"
                        style={{
                          background: 'var(--bg)',
                          margin: '0 12px 12px',
                          borderRadius: '8px',
                          padding: '16px',
                        }}
                      >
                        <div className="space-y-2">
                          <div className="flex gap-4">
                            <span style={{ color: 'var(--grey)', width: '80px', display: 'inline-block' }}>UID</span>
                            <span style={{ fontSize: '12px', color: 'var(--grey-light)' }}>{u.id}</span>
                          </div>
                          <div className="flex gap-4 items-center">
                            <span style={{ color: 'var(--grey)', width: '80px', display: 'inline-block' }}>이메일</span>
                            {editingId === u.id ? (
                              <div className="flex gap-2 items-center">
                                <input
                                  value={editEmail}
                                  onChange={e => setEditEmail(e.target.value)}
                                  className="text-sm px-2 py-1 rounded"
                                  style={{ background: 'var(--card)', border: '1px solid var(--card-light)' }}
                                />
                                <button
                                  onClick={() => saveEdit(u.id)}
                                  className="text-xs px-2 py-1 rounded font-bold text-black"
                                  style={{ background: 'var(--accent)' }}
                                >
                                  저장
                                </button>
                                <button
                                  onClick={() => setEditingId(null)}
                                  className="text-xs px-2 py-1 rounded"
                                  style={{ color: 'var(--grey)' }}
                                >
                                  취소
                                </button>
                              </div>
                            ) : (
                              <span>{u.email || '없음'}</span>
                            )}
                          </div>
                          <div className="flex gap-4">
                            <span style={{ color: 'var(--grey)', width: '80px', display: 'inline-block' }}>가입일</span>
                            <span>{fmt(u.createdAt)}</span>
                          </div>
                          <div className="flex gap-4">
                            <span style={{ color: 'var(--grey)', width: '80px', display: 'inline-block' }}>저장 수</span>
                            <span>{u.savedCount}개</span>
                          </div>
                          <div className="flex gap-4 items-center">
                            <span style={{ color: 'var(--grey)', width: '80px', display: 'inline-block' }}>등급</span>
                            <button
                              onClick={() => togglePremium(u)}
                              className="text-xs px-3 py-1 rounded font-bold"
                              style={{
                                background: u.premium ? 'var(--accent)' : 'var(--card-light)',
                                color: u.premium ? '#000' : 'var(--grey)',
                              }}
                            >
                              {u.premium ? 'PRO 회원' : '일반 회원'}
                            </button>
                          </div>
                        </div>
                      </div>
                    </td>
                  </tr>
                )}
              </>
            ))}
          </tbody>
        </table>
        {users.length === 0 && (
          <p className="text-center py-12" style={{ color: 'var(--grey)' }}>등록된 회원이 없습니다</p>
        )}
        {users.length > 0 && filtered.length === 0 && (
          <p className="text-center py-12" style={{ color: 'var(--grey)' }}>검색 결과가 없습니다</p>
        )}
      </div>
    </div>
  );
}
