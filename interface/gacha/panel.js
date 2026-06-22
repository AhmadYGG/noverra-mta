'use strict';

const REEL_SYMBOLS = ['?', '$', '7', '&#9733;', '&#9832;', '&#127922;'];
let spinning = false;

const $ = id => document.getElementById(id);

// ── Window bridge ──

window.setCost = cost => { $('cost-val').textContent = cost; };

window.showResult = data => {
  spinning = false;
  const reels = [1, 2, 3].map(i => $(`reel-${i}`));
  reels.forEach(r => r.classList.remove('spinning'));
  const sym = () => REEL_SYMBOLS[Math.floor(Math.random() * REEL_SYMBOLS.length)];
  reels.forEach(r => { r.innerHTML = sym(); });
  const result = $('result');
  result.innerHTML = `<span class="text-yellow" style="font-size:20px">${esc(data.result || '')}</span>`;
  result.style.color = '#ffd700';
};

window.showHistory = history => {
  const list = $('history-list');
  list.innerHTML = '';
  if (!history?.length) {
    list.innerHTML = '<div class="text-gray text-center p-4">No history yet.</div>';
    return;
  }
  history.forEach(h => {
    const time = h.timestamp ? new Date(h.timestamp * 1000).toLocaleTimeString() : '-';
    const div = document.createElement('div');
    div.className = 'h-item';
    div.innerHTML = `<span class="h-time">[${time}]</span><span class="h-name">${esc(h.item_name)}</span> <span class="text-gray">(${esc(h.result)})</span>`;
    list.appendChild(div);
  });
};

// ── Spin ──

$('btn-spin').addEventListener('click', () => {
  if (spinning) return;
  spinning = true;
  [1, 2, 3].forEach(i => $(`reel-${i}`).classList.add('spinning'));
  $('result').innerHTML = '<span class="text-yellow animate-pulse">Spinning...</span>';
  bridge.emit('spin');
});

// ── Tabs ──

document.querySelectorAll('.tab').forEach(tab => {
  tab.addEventListener('click', () => {
    document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
    document.querySelectorAll('.tab-content').forEach(tc => tc.classList.remove('active'));
    tab.classList.add('active');
    const section = $(`tab-${tab.dataset.tab}`);
    if (section) section.classList.add('active');
    if (tab.dataset.tab === 'history') bridge.emit('history');
  });
});

// ── Close ──

$('btn-close').addEventListener('click', () => bridge.emit('close'));
document.addEventListener('keydown', e => { if (e.key === 'Escape') bridge.emit('close'); });

const esc = s => (typeof s === 'string' ? s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;') : s);
