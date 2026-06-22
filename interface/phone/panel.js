'use strict';

let phoneData = { number: '-', contacts: [], messages: [] };
let convWith = null;

const $ = id => document.getElementById(id);
const esc = s => (typeof s === 'string' ? s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;') : s);

// ── Window bridge ──

window.onBridgeUpdate = data => {
  phoneData = data;
  $('my-number').textContent = data.number || '-';
  renderContacts();
  renderSMS();
};

window.recvSMS = (from, message, ts) => {
  phoneData.messages.unshift({ sender_id: 0, receiver_id: 0, message, timestamp: ts, from });
  renderSMS();
  if (convWith === from) renderConversation(from);
  showNotif(`SMS dari ${from}`, message);
};

// ── Navigation ──

const showPage = id => {
  document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
  const page = $(`page-${id}`);
  if (page) page.classList.add('active');
};

document.querySelectorAll('.back-btn').forEach(btn =>
  btn.addEventListener('click', () => showPage(btn.dataset.back))
);

document.querySelectorAll('.app-btn').forEach(btn =>
  btn.addEventListener('click', () => {
    const app = btn.dataset.app;
    if (app === 'contacts') { renderContacts(); showPage('contacts'); }
    else if (app === 'sms') { renderSMS(); showPage('sms'); }
    else if (app === 'dialer') { $('dialer-num').textContent = ''; showPage('dialer'); }
  })
);

// ── Notifications ──

const showNotif = (title, body) => {
  const area = $('notif-area');
  const el = document.createElement('div');
  el.className = 'notif';
  el.innerHTML = `<b>${esc(title)}</b><br>${esc(body)}`;
  area.appendChild(el);
  setTimeout(() => el.remove(), 3000);
};

// ── Contacts ──

const renderContacts = () => {
  const list = $('contacts-list');
  list.innerHTML = '';
  const contacts = phoneData.contacts || [];
  contacts.forEach(c => {
    const div = document.createElement('div');
    div.className = 'contact';
    div.innerHTML = `<span class="cname">${esc(c.contact_name)}</span><span class="cnum">${esc(c.phone_number)}</span>`;
    div.addEventListener('click', () => {
      convWith = c.phone_number;
      $('conv-title').textContent = c.contact_name;
      renderConversation(c.phone_number);
      showPage('conversation');
    });
    list.appendChild(div);
  });
  if (!contacts.length) list.innerHTML = '<div class="text-gray text-center p-3">No contacts</div>';
};

// ── SMS ──

const renderSMS = () => {
  const list = $('sms-list');
  list.innerHTML = '';
  const convs = {};
  (phoneData.messages || []).forEach(m => {
    const other = m.sender_id === 0 ? (m.from || '-') : (phoneData.number || '-');
    if (!convs[other]) convs[other] = { num: other, last: m.message, msg: m };
  });
  const keys = Object.keys(convs);
  keys.forEach(num => {
    const c = convs[num];
    const div = document.createElement('div');
    div.className = 'sms-item';
    div.innerHTML = `<div class="ssender">${esc(num)}</div><div class="spreview">${esc(c.last || '')}</div>`;
    div.addEventListener('click', () => {
      convWith = num;
      $('conv-title').textContent = num;
      renderConversation(num);
      showPage('conversation');
    });
    list.appendChild(div);
  });
  if (!keys.length) list.innerHTML = '<div class="text-gray text-center p-3">No messages</div>';
};

const renderConversation = num => {
  const msgs = $('conv-messages');
  msgs.innerHTML = '';
  (phoneData.messages || []).forEach(m => {
    const isMine = m.sender_id !== 0;
    const isRelevant = isMine ? true : m.from === num;
    if (!isRelevant) return;
    const div = document.createElement('div');
    div.className = `msg ${isMine ? 'mine' : 'theirs'}`;
    div.textContent = m.message;
    msgs.appendChild(div);
  });
  msgs.scrollTop = msgs.scrollHeight;
};

// Send SMS
$('btn-send-sms').addEventListener('click', () => {
  const input = $('conv-msg');
  const msg = input.value.trim();
  if (msg && convWith) { bridge.emit('sms', convWith, msg); input.value = ''; }
});
$('conv-msg').addEventListener('keydown', e => { if (e.key === 'Enter') $('btn-send-sms').click(); });

// ── Dialer ──

document.querySelectorAll('.dbtn[data-n]').forEach(btn =>
  btn.addEventListener('click', () => {
    $('dialer-num').textContent += btn.dataset.n;
  })
);

$('dialer-call').addEventListener('click', () => {
  const num = $('dialer-num').textContent;
  if (num) {
    convWith = num;
    $('conv-title').textContent = num;
    renderConversation(num);
    showPage('conversation');
  }
});

$('dialer-clear').addEventListener('click', () => { $('dialer-num').textContent = ''; });

// ── Add Contact ──

$('btn-add-contact').addEventListener('click', () => {
  showModal('Add Contact',
    `<label class="text-xs text-gray">Name:</label><input id="ac-name" placeholder="Name" class="mt-1 mb-2">
     <label class="text-xs text-gray">Number:</label><input id="ac-num" placeholder="Phone number" class="mt-1">`,
    [
      { text: 'Save', cls: 'btn-primary', cb: () => bridge.emit('addContact', $('ac-name').value, $('ac-num').value) },
      { text: 'Cancel', cb: () => {} }
    ]
  );
});

// ── Modal ──

const showModal = (title, body, buttons) => {
  $('modal-title').textContent = title;
  $('modal-body').innerHTML = body;
  const btns = $('modal-btns');
  btns.innerHTML = '';
  buttons.forEach(({ text, cls = '', cb }) => {
    const el = document.createElement('button');
    el.className = `btn btn-sm ${cls}`;
    el.textContent = text;
    el.addEventListener('click', () => { cb(); closeModal(); });
    btns.appendChild(el);
  });
  $('modal-overlay').classList.remove('hidden');
};
const closeModal = () => $('modal-overlay').classList.add('hidden');

// ── Clock ──

const updateClock = () => {
  const d = new Date();
  $('time').textContent = `${String(d.getHours()).padStart(2,'0')}:${String(d.getMinutes()).padStart(2,'0')}`;
};
setInterval(updateClock, 1000);
updateClock();

// Close
document.addEventListener('keydown', e => { if (e.key === 'Escape') bridge.emit('close'); });
