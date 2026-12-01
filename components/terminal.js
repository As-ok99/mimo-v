// Terminal component — typing effect + simulated commands
// Uses async character insertion + white-space: pre-wrap

export function initTerminal() {
  const termBody = document.getElementById('termBody');
  const termCursor = document.getElementById('termCursor');
  if (!termBody) return;

  let busy = false;

  const sleep = (ms) => new Promise(r => setTimeout(r, ms));

  // Type one line character-by-character, inserting above the idle prompt.
  async function typeLine(text, opts = {}) {
    const { prompt = false, cls = '', speed = 18 } = opts;
    const div = document.createElement('div');
    div.className = 'term-line ' + cls;
    if (prompt) {
      const p = document.createElement('span');
      p.className = 'text-accent2';
      p.textContent = 'user@mimo:~$ ';
      div.appendChild(p);
    }
    const span = document.createElement('span');
    div.appendChild(span);
    termBody.insertBefore(div, termCursor);
    termBody.scrollTop = termBody.scrollHeight;

    await new Promise(resolve => {
      let i = 0;
      (function tick() {
        if (i <= text.length) {
          span.textContent = text.slice(0, i++);
          setTimeout(tick, speed);
        } else resolve();
      })();
    });
    termBody.scrollTop = termBody.scrollHeight;
  }

  // Common command handlers
  async function cmdCheckSystem() {
    await typeLine('check-system --all', { prompt: true, speed: 24 });
    await typeLine('✔ Initializing system scan…', { cls: 'text-muted', speed: 8 });
    await sleep(120);
    await typeLine('• CPU  : 4 cores @ 2.4 GHz   →  42% load',   { speed: 6 });
    await typeLine('• MEM  : 6.2 GB / 8.0 GB    →  78%',         { speed: 6 });
    await typeLine('• DISK : 128 GB / 256 GB    →  50%',         { speed: 6 });
    await typeLine('• GPU  : Mali-G710 · integrated',             { speed: 6 });
    await typeLine('• OS   : Android 13 · Termux 0.118',          { speed: 6 });
    await typeLine('✔ Scan complete in 0.42s', { cls: 'text-accent2', speed: 8 });
  }

  async function cmdBuild() {
    await typeLine('npm run build', { prompt: true, speed: 24 });
    await typeLine('▸ Compiling TypeScript…',        { cls: 'text-muted', speed: 8 }); await sleep(160);
    await typeLine('▸ Bundling Tailwind + JS…',      { cls: 'text-muted', speed: 8 }); await sleep(160);
    await typeLine('▸ Optimizing images…',           { cls: 'text-muted', speed: 8 }); await sleep(200);
    await typeLine('✔ Build successful in 1.24s', { cls: 'text-accent2', speed: 8 });
    await typeLine('  dist/index.html   12.4 KB', { speed: 6 });
    await typeLine('  dist/app.js        8.1 KB',  { speed: 6 });
  }

  async function cmdClear() {
    await typeLine('clear', { prompt: true, speed: 22 });
    termBody.innerHTML = '';
    termBody.appendChild(termCursor);
    await sleep(150);
    await typeLine('✔ Terminal cleared', { cls: 'text-muted', speed: 10 });
  }

  const COMMANDS = { check: cmdCheckSystem, build: cmdBuild, clear: cmdClear };

  document.querySelectorAll('[data-cmd]').forEach(btn => {
    btn.addEventListener('click', async () => {
      if (busy) return;
      busy = true;
      try { await COMMANDS[btn.dataset.cmd](); }
      finally { busy = false; }
    });
  });
}