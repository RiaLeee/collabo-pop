// CollaboPop 브랜드 컬러 테마
export function applyTheme() {
  const root = document.documentElement;
  root.style.setProperty('--bg', '#0D0D0D');
  root.style.setProperty('--card', '#1A1A1A');
  root.style.setProperty('--card-light', '#242424');
  root.style.setProperty('--grey', '#888888');
  root.style.setProperty('--grey-light', '#AAAAAA');
  root.style.setProperty('--divider', '#2A2A2A');
  root.style.setProperty('--text', '#FFFFFF');

  // Brand Colors
  root.style.setProperty('--accent', '#C8FF00');   // 라임
  root.style.setProperty('--pink', '#FF6B9D');     // 핑크
  root.style.setProperty('--cyan', '#00D4FF');      // 시안
  root.style.setProperty('--purple', '#A855F7');    // 퍼플
}
