const $ = selector => document.querySelector(selector);
const draft = $('#draft');
const keys = $('#keys');
const pairs = 'гъ гь гӀ къ кь кӀ лъ тӀ хъ хь хӀ цӀ чӀ'.split(' ');
const numbers = ['1234567890', '-/:;()₽&@"', ".,?!'«»", '+*=#%_ё'];
const symbols = ['[]{}#%^*+=', '_\\|~<>€$£¥', '.,?!…—№', '•°§±÷×ё'];
const faces = [
  '😀 😃 😄 😁 😆 😅 😂 🤣',
  '😊 🙂 🙃 😉 😍 😘 😎 🥳',
  '🤔 🫡 😮 😢 😭 😡 😴 🤗',
  '👍 👋 👏 🤝 🙏 ❤️ ⛰️ ☀️'
];
const graphemes = new Intl.Segmenter('av', { granularity: 'grapheme' });
let avar = true;
let layout = 'letters';
let shift = 'once';
let lastShift = -Infinity;
let caret = -1;
let hideNotice;

function notify(message) {
  clearTimeout(hideNotice);
  $('#notice').textContent = message;
  hideNotice = setTimeout(() => $('#notice').textContent = '', 2300);
}

function resizeDraft() {
  draft.style.height = 'auto';
  draft.style.height = draft.scrollHeight + 'px';
  $('#clear').disabled = !draft.value;
  $('#duplicate').disabled = !draft.value;
}

function syncCase() {
  caret = draft.selectionStart;
  if (shift !== 'locked') {
    shift = /(?:^|[.!?\n])\s*$/u.test(draft.value.slice(0, caret)) ? 'once' : 'off';
    updateCase();
  }
  lastShift = -Infinity;
}

function draftChanged() {
  resizeDraft();
  if (draft.selectionEnd === draft.value.length) draft.scrollTop = draft.scrollHeight;
  syncCase();
}

function edit(text, from = draft.selectionStart, to = draft.selectionEnd) {
  draft.focus({ preventScroll: true });
  draft.setRangeText(text, from, to, 'end');
  draftChanged();
}

function erase() {
  let start = draft.selectionStart;
  const end = draft.selectionEnd;
  if (start === end) {
    if (!start) return;
    start = graphemes.segment(draft.value).containing(start - 1).index;
  }
  edit('', start, end);
}

function row(type = '') {
  const line = document.createElement('div');
  line.className = 'row ' + type;
  return keys.appendChild(line);
}

function key(line, value, style = '', units = 1, label = '', icon = '') {
  const button = document.createElement('button');
  button.type = 'button';
  button.className = ('key ' + style).trim();
  button.dataset.value = value;
  if (units !== 1) button.style.setProperty('--units', units);
  if (label) button.setAttribute('aria-label', label);
  const cap = document.createElement('span');
  cap.className = 'cap';
  if (icon) cap.innerHTML = '<svg aria-hidden="true"><use href="#' + icon + '"/></svg>';
  else cap.textContent = value;
  button.append(cap);
  return line.appendChild(button);
}

function letters(line, values) {
  for (const char of values) {
    const btn = key(line, char, 'letter');
    if (char === 'е') btn.title = 'Удерживайте для ё';
  }
}

function capitalise(value) {
  // A single Shift capitalises only the first letter of a digraph.
  if (shift === 'locked') return value.toUpperCase();
  if (shift === 'once') return value[0].toUpperCase() + value.slice(1);
  return value;
}

function updateCase() {
  if (layout !== 'letters') return;
  for (const btn of keys.querySelectorAll('.letter')) {
    btn.firstChild.textContent = capitalise(btn.dataset.value);
  }
  const toggle = keys.querySelector('[data-value="shift"]');
  toggle.classList.toggle('shifted', shift !== 'off');
  toggle.setAttribute('aria-pressed', shift !== 'off');
  toggle.setAttribute('aria-label', shift === 'locked' ? 'Снять фиксацию регистра' : 'Shift');
  toggle.querySelector('use').setAttribute('href', shift === 'locked' ? '#caps' : '#shift');
}

function draw() {
  keys.replaceChildren();
  if (layout === 'letters') {
    if (avar) letters(row('pairs'), pairs);
    letters(row(), 'йцукенгшщзхъ');
    const middle = row();
    letters(middle, 'фывапролджэ');
    if (avar) key(middle, 'Ӏ', 'palochka', 1, 'Ӏ — палочка');
    else letters(middle, 'ё');
    const last = row();
    key(last, 'shift', 'utility', 1.5, 'Shift', 'shift');
    letters(last, 'ячсмитьбю');
    key(last, 'erase', 'utility', 1.5, 'Удалить', 'erase');
    updateCase();
  } else if (layout === 'emoji') {
    for (const group of faces) {
      const line = row();
      for (const char of group.split(' ')) key(line, char, 'emoji');
    }
  } else {
    const groups = layout === '123' ? numbers : symbols;
    for (const [i, group] of groups.entries()) {
      const line = row('aux');
      if (i === 3) key(line, layout === '123' ? '#+=' : '123', 'action', 1.5);
      for (const char of group) key(line, char);
      if (i === 3) key(line, 'erase', 'utility', 1.5, 'Удалить', 'erase');
    }
  }
  const bottom = row();
  key(bottom, layout === 'letters' ? '123' : 'АБВ', 'action', 1.8);
  if (layout === 'emoji') key(bottom, 'erase', 'utility', 1.35, 'Удалить', 'erase');
  else key(bottom, 'emoji', 'utility', 1.35, 'Эмодзи', 'smile');
  key(bottom, ',');
  key(bottom, ' ', 'space', 5, 'Пробел').firstChild.textContent = avar ? 'Авар мацӀ' : 'Русский';
  key(bottom, '.');
  key(bottom, '\n', 'utility', 1.85, 'Новая строка', 'enter');
}

function press(button) {
  if (caret !== draft.selectionStart) syncCase();
  const value = button.dataset.value;
  switch (value) {
    case 'shift': {
      const now = performance.now();
      if (shift !== 'locked' && now - lastShift < 380) shift = 'locked';
      else shift = shift === 'off' ? 'once' : 'off';
      lastShift = now;
      updateCase();
      return;
    }
    case 'erase': return erase();
    case '123':
    case '#+=':
    case 'emoji':
    case 'АБВ':
      layout = value === 'АБВ' ? 'letters' : value;
      draw();
      return;
    default:
      edit(button.classList.contains('letter') ? capitalise(value) : value);
  }
}

// Keep the selection in the draft while tapping keys. Keyboard shortcuts
// and assistive technologies still activate the native button click.
document.querySelector('main').addEventListener('mousedown', event => {
  if (event.target.closest('button')) event.preventDefault();
});
keys.addEventListener('click', event => {
  const btn = event.target.closest('.key');
  if (btn && !(event.detail && btn.dataset.held)) press(btn);
});
keys.addEventListener('contextmenu', event => event.preventDefault());
keys.addEventListener('pointerdown', event => {
  const btn = event.target.closest('.key');
  if (!btn || event.button !== 0) return;
  const value = btn.dataset.value;
  btn.setPointerCapture(event.pointerId);
  btn.classList.add('pressed');
  delete btn.dataset.held;
  let repeat;
  const delay = setTimeout(() => {
    if (value === 'erase') {
      btn.dataset.held = 'true';
      erase();
      repeat = setInterval(erase, 85);
    } else if (value === 'е') {
      btn.dataset.held = 'true';
      btn.classList.add('held');
      btn.firstChild.textContent = capitalise('ё');
    }
  }, 420);

  function release(up) {
    if (up.pointerId !== event.pointerId) return;
    clearTimeout(delay);
    clearInterval(repeat);
    btn.classList.remove('pressed', 'held');
    if (value === 'е' && btn.dataset.held) {
      if (up.type === 'pointerup') edit(capitalise('ё'));
      btn.firstChild.textContent = capitalise(value);
    }
    for (const type of ['pointerup', 'pointercancel', 'lostpointercapture']) btn.removeEventListener(type, release);
  }
  for (const type of ['pointerup', 'pointercancel', 'lostpointercapture']) btn.addEventListener(type, release);
});

$('#clear').onclick = () => edit('', 0, draft.value.length);
$('#duplicate').onclick = async () => {
  try {
    await navigator.clipboard.writeText(draft.value);
    $('#duplicate use').setAttribute('href', '#done');
    setTimeout(() => $('#duplicate use').setAttribute('href', '#copy'), 1500);
    notify('Текст скопирован');
  } catch {
    draft.focus();
    draft.select();
    notify('Текст выделен. Выберите «Скопировать» в меню.');
  }
};
$('#language').onclick = () => {
  avar = !avar;
  layout = 'letters';
  draw();
  notify(avar ? 'Аварская раскладка' : 'Русская раскладка');
};
$('#voice').onclick = () => notify('В макете диктовка отключена');
$('#theme').onclick = () => {
  const dark = document.documentElement.classList.toggle('dark');
  $('#theme use').setAttribute('href', dark ? '#sun' : '#moon');
  $('#theme').title = dark ? 'Светлая тема' : 'Тёмная тема';
  $('#theme').setAttribute('aria-label', $('#theme').title);
};
$('#help').onclick = () => $('dialog').showModal();
$('#dismiss').onclick = () => $('dialog').close();
$('dialog').onclick = event => {
  const dialog = event.currentTarget;
  if (event.target !== dialog) return;
  const rect = dialog.getBoundingClientRect();
  if (event.clientX < rect.left || event.clientX > rect.right ||
      event.clientY < rect.top || event.clientY > rect.bottom) dialog.close();
};
draft.addEventListener('input', draftChanged);
draft.addEventListener('selectionchange', () => {
  if (caret !== draft.selectionStart) syncCase();
});
window.addEventListener('resize', resizeDraft);
draw();
draft.focus({ preventScroll: true });
draft.setSelectionRange(draft.value.length, draft.value.length);
draftChanged();
