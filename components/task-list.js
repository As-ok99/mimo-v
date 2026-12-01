// Task list component — add / toggle / delete
// Uses local state rendered into the page

export function initTaskList() {
  let tasks = [
    { id: 1, text: 'ทดสอบปุ่มสลับธีม (Dark / Matrix)', done: false },
    { id: 2, text: 'ตรวจสอบ Typing Effect ใน Terminal', done: true },
    { id: 3, text: 'Responsive บนมือถือแนวตั้ง',        done: false },
    { id: 4, text: 'เพิ่มงานใหม่ผ่านช่อง Add',           done: false },
  ];
  let nextId = 5;

  const taskList = document.getElementById('taskList');
  const taskInput = document.getElementById('taskInput');
  const taskCount = document.getElementById('taskCount');

  function renderTasks() {
    taskList.innerHTML = '';
    tasks.forEach(t => {
      const row = document.createElement('div');
      row.className = 'task-row flex items-center gap-3 px-3 py-2 rounded-lg border-transparent ' + (t.done ? 'task-done' : '');
      row.dataset.id = t.id;

      const check = document.createElement('button');
      check.className = 'task-check text-xs font-bold';
      check.innerHTML = t.done ? '✓' : '';
      check.setAttribute('aria-label', 'toggle');
      check.addEventListener('click', () => toggleTask(t.id));

      const text = document.createElement('span');
      text.className = 'task-text flex-1 text-sm';
      text.textContent = t.text;

      const del = document.createElement('button');
      del.className = 'text-muted hover:text-red-400 transition-colors px-1 text-sm';
      del.textContent = '✕';
      del.setAttribute('aria-label', 'delete');
      del.addEventListener('click', () => deleteTask(t.id));

      row.append(check, text, del);
      taskList.appendChild(row);
    });
    const done = tasks.filter(t => t.done).length;
    taskCount.textContent = `${done}/${tasks.length} done`;
  }

  function toggleTask(id) {
    const t = tasks.find(x => x.id === id);
    if (t) t.done = !t.done;
    renderTasks();
  }
  function deleteTask(id) {
    tasks = tasks.filter(x => x.id !== id);
    renderTasks();
  }
  function addTask(text) {
    if (!text.trim()) return;
    tasks.unshift({ id: nextId++, text: text.trim(), done: false });
    renderTasks();
  }

  document.getElementById('addTaskBtn').addEventListener('click', () => {
    addTask(taskInput.value);
    taskInput.value = '';
    taskInput.focus();
  });
  taskInput.addEventListener('keydown', (e) => {
    if (e.key === 'Enter') {
      addTask(taskInput.value);
      taskInput.value = '';
    }
  });

  renderTasks();
}