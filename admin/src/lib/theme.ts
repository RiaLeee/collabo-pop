// 네온 라임 + 블랙 고정 테마
export function applyTheme() {
  const root = document.documentElement;
  root.style.setProperty('--bg', '#0D0D0D');
  root.style.setProperty('--card', '#1A1A1A');
  root.style.setProperty('--card-light', '#242424');
  root.style.setProperty('--accent', '#C8FF00');
  root.style.setProperty('--grey', '#888888');
  root.style.setProperty('--grey-light', '#AAAAAA');
  root.style.setProperty('--red', '#FF4444');
  root.style.setProperty('--divider', '#2A2A2A');
  root.style.setProperty('--text', '#FFFFFF');
}
