// Theme toggle component — Dark / Matrix Green
// Uses CSS variables on :root for swap

export function initThemeToggle() {
  const html = document.documentElement;
  const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
  html.setAttribute('data-theme', prefersDark ? 'matrix' : 'dark');

  const themeToggle = document.createElement('button');
  themeToggle.className = 'btn-ghost rounded-xl px-4 py-2 text-sm font-medium';
  themeToggle.innerHTML = `
    <span id="themeIcon">🌙</span>
    <span id="themeLabel">Matrix Green</span>
  `;

  themeToggle.addEventListener('click', () => {
    const current = html.getAttribute('data-theme');
    html.setAttribute('data-theme', current === 'dark' ? 'matrix' : 'dark');
  });

  // Inject into gallery if not already present
  if (!document.getElementById('themeToggle')) {
    const header = document.querySelector('header');
    if (header) {
      header.appendChild(themeToggle);
    }
  }
}

// Initialize on load
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initThemeToggle);
} else {
  initThemeToggle();
}