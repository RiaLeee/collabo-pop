import { BrowserRouter, Routes, Route, Navigate, Link } from 'react-router-dom';
import { useState, useEffect } from 'react';
import Dashboard from './pages/Dashboard';
import EventCreate from './pages/EventCreate';
import EventList from './pages/EventList';
import InquiryList from './pages/InquiryList';
import Login from './pages/Login';
import KeywordScan from './pages/KeywordScan';
import EventArchive from './pages/EventArchive';
import UserList from './pages/UserList';


function App() {
  const [isAdmin, setIsAdmin] = useState(false);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    setIsAdmin(sessionStorage.getItem('admin') === 'true');
    setLoading(false);
  }, []);

  const handleLogin = (id: string, pw: string): boolean => {
    if (id === 'admin' && pw === 'admin1234') {
      sessionStorage.setItem('admin', 'true');
      setIsAdmin(true);
      return true;
    }
    return false;
  };

  const handleLogout = () => {
    sessionStorage.removeItem('admin');
    setIsAdmin(false);
  };

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <p style={{ color: 'var(--grey)' }}>로딩 중...</p>
      </div>
    );
  }

  if (!isAdmin) {
    return (
      <BrowserRouter>
        <Routes>
          <Route path="*" element={<Login onLogin={handleLogin} />} />
        </Routes>
      </BrowserRouter>
    );
  }

  return (
    <BrowserRouter>
      <div className="min-h-screen">
        {/* 헤더 */}
        <header className="flex justify-between items-center px-6 py-4 border-b" style={{ borderColor: 'var(--card-light)' }}>
          <Link to="/" className="font-bold text-lg" style={{ textDecoration: 'none' }}>
            <span style={{ color: '#C8FF00' }}>C</span>
            <span style={{ color: '#FF6B9D' }}>o</span>
            <span style={{ color: '#00D4FF' }}>l</span>
            <span style={{ color: '#A855F7' }}>l</span>
            <span style={{ color: '#C8FF00' }}>a</span>
            <span style={{ color: '#FF6B9D' }}>b</span>
            <span style={{ color: '#00D4FF' }}>o</span>
            <span style={{ color: '#A855F7' }}>P</span>
            <span style={{ color: '#C8FF00' }}>o</span>
            <span style={{ color: '#FF6B9D' }}>p</span>
            <span style={{ color: 'var(--grey)' }}> Admin</span>
          </Link>
          <nav className="flex gap-4 items-center">
            <Link to="/events" className="text-sm" style={{ color: 'var(--grey)', textDecoration: 'none' }}>이벤트</Link>
            <Link to="/inquiries" className="text-sm" style={{ color: 'var(--grey)', textDecoration: 'none' }}>문의</Link>
            <Link to="/users" className="text-sm" style={{ color: 'var(--grey)', textDecoration: 'none' }}>회원</Link>
            <Link to="/scan" className="text-sm" style={{ color: 'var(--grey)', textDecoration: 'none' }}>AI 스캔</Link>
            <button
              onClick={handleLogout}
              className="text-sm px-3 py-1 rounded"
              style={{ color: 'var(--grey)', background: 'var(--card)' }}
            >
              로그아웃
            </button>
          </nav>
        </header>

        {/* 컨텐츠 */}
        <Routes>
          <Route path="/" element={<Dashboard />} />
          <Route path="/events" element={<EventList />} />
          <Route path="/events/create" element={<EventCreate />} />
          <Route path="/events/ended" element={<EventArchive />} />
          <Route path="/inquiries" element={<InquiryList />} />
          <Route path="/users" element={<UserList />} />
          <Route path="/scan" element={<KeywordScan />} />

          <Route path="*" element={<Navigate to="/" />} />
        </Routes>
      </div>
    </BrowserRouter>
  );
}

export default App;
