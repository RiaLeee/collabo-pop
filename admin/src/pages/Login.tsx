import { useState } from 'react';

interface LoginProps {
  onLogin: (id: string, pw: string) => boolean;
}

export default function Login({ onLogin }: LoginProps) {
  const [id, setId] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    if (!onLogin(id, password)) {
      setError('아이디 또는 비밀번호가 틀렸습니다');
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center">
      <form onSubmit={handleSubmit} className="w-full max-w-sm space-y-4 p-8 rounded-xl" style={{ background: 'var(--card)' }}>
        <h1 className="text-2xl font-bold text-center" style={{ color: 'var(--accent)' }}>
          CollaboPop Admin
        </h1>
        <input
          type="text"
          placeholder="아이디"
          value={id}
          onChange={e => setId(e.target.value)}
          className="w-full"
          required
        />
        <input
          type="password"
          placeholder="비밀번호"
          value={password}
          onChange={e => setPassword(e.target.value)}
          className="w-full"
          required
        />
        {error && <p className="text-sm" style={{ color: 'var(--pink)' }}>{error}</p>}
        <button
          type="submit"
          className="w-full py-3 rounded-lg font-bold text-black"
          style={{ background: 'var(--accent)' }}
        >
          로그인
        </button>
      </form>
    </div>
  );
}
