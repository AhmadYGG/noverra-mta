'use strict';

let items = [];
let dragItem = null;
let slots = 30;

const $ = id => document.getElementById(id);

// ── Render ──

const renderGrid = () => {
  const grid = $('grid');
  grid.innerHTML = '';
  for (let i = 1; i <= slots; i++) {
    const item = items.find(it => it.slot === i && it.equip_slot === 0);
    const cell = document.createElement('div');
    cell.className = `cell${item ? ' has-item' : ''}`;
    cell.dataset.slot = i;
    if (item) {
      cell.dataset.itemId = item.id;
      cell.innerHTML = `<div class="iname">${esc(item.item_name)}</div>${item.quantity > 1 ? `<div class="iqty">x${item.quantity}</div>` : ''}`;
      cell.addEventListener('click', () => showItemMenu(item.id));
      cell.addEventListener('mouseenter', e => showTooltip(e, item));
      cell.addEventListener('mouseleave', () => hideTooltip());
    }
    cell.addEventListener('dragover', e => { e.preventDefault(); cell.classList.add('drag-over'); });
    cell.addEventListener('dragleave', () => cell.classList.remove('drag-over'));
    cell.addEventListener('drop', e => {
      e.preventDefault();
      cell.classList.remove('drag-over');
      if (dragItem) bridge.emit('move', dragItem, parseInt(cell.dataset.slot));
      dragItem = null;
    });
    grid.appendChild(cell);
  }
};

const renderEquip = () => {
  for (let es = 1; es <= 5; es++) {
    const el = $(`es-${es}`);
    if (!el) continue;
    const item = items.find(it => it.equip_slot === es);
    el.textContent = item ? item.item_name : '';
    el.parentElement.className = `equip-slot${item ? ' has-item' : ''}`;
    const parent = el.parentElement;
    parent.addEventListener('dragover', e => { e.preventDefault(); parent.classList.add('droppable'); });
    parent.addEventListener('dragleave', () => parent.classList.remove('droppable'));
    parent.addEventListener('drop', e => {
      e.preventDefault();
      parent.classList.remove('droppable');
      if (dragItem) bridge.emit('equip', dragItem, es);
      dragItem = null;
    });
    parent.addEventListener('click', () => {
      const it = items.find(x => x.equip_slot === es);
      if (it) bridge.emit('unequip', it.id);
    });
  }
};

// ── Tooltip ──

const showTooltip = (e, item) => {
  const tt = $('tooltip');
  tt.innerHTML = `<b>${esc(item.item_name)}</b><br><span class="text-gray">${item.item_type} x${item.quantity}</span>`;
  tt.style.display = 'block';
  tt.style.left = `${e.clientX + 14}px`;
  tt.style.top = `${e.clientY + 10}px`;
};
const hideTooltip = () => $('tooltip').style.display = 'none';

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

const showItemMenu = itemId => {
  const item = items.find(it => it.id === itemId);
  if (!item) return;
  let html = `<div class="text-base font-bold text-white mb-1">${esc(item.item_name)}</div>`;
  html += `<div class="text-xs text-gray mb-2">Type: ${item.item_type} | Qty: ${item.quantity}</div>`;
  if (item.equip_slot > 0) {
    html += `<button class="btn btn-sm" onclick="bridge.emit('unequip',${itemId});closeModal()">Unequip</button>`;
  } else {
    if (['food','drink','medical'].includes(item.item_type)) {
      html += `<button class="btn btn-sm btn-primary" onclick="bridge.emit('use',${itemId});closeModal()">Use</button> `;
    }
    if (item.item_type === 'clothing') {
      html += `<button class="btn btn-sm btn-purple" onclick="bridge.emit('equip',${itemId},1);closeModal()">Equip</button> `;
    }
    html += `<button class="btn btn-sm" onclick="showGive(${itemId})">Give</button> `;
    html += `<button class="btn btn-sm btn-danger" onclick="showDrop(${itemId})">Drop</button>`;
  }
  showModal(item.item_name, html, [{ text: 'Cancel', cb() {} }]);
};

const showGive = itemId => {
  closeModal();
  showModal('Give Item',
    `<label class="text-xs text-gray">Target Character ID:</label><input id="g-target" placeholder="Character ID" class="mt-1 mb-2">
     <label class="text-xs text-gray">Quantity:</label><input id="g-qty" value="1" class="mt-1">`,
    [
      { text: 'Give', cls: 'btn-primary', cb: () => bridge.emit('give', parseInt($('g-target').value), itemId, parseInt($('g-qty').value || '1')) },
      { text: 'Cancel', cb: () => {} }
    ]
  );
};

const showDrop = itemId => {
  closeModal();
  const item = items.find(it => it.id === itemId);
  showModal('Drop Item',
    `<label class="text-xs text-gray">Quantity (max ${item.quantity}):</label><input id="d-qty" value="${item.quantity}" class="mt-1">`,
    [
      { text: 'Drop', cls: 'btn-danger', cb: () => bridge.emit('drop', itemId, parseInt($('d-qty').value || '1')) },
      { text: 'Cancel', cb: () => {} }
    ]
  );
};

// ── Event bridge ──

window.onBridgeUpdate = data => {
  items = data.items || [];
  slots = data.slots || 30;
  renderGrid();
  renderEquip();
};

// Drag start via mousedown
document.addEventListener('mousedown', e => {
  const cell = e.target.closest('.cell.has-item');
  if (cell?.dataset.itemId) dragItem = parseInt(cell.dataset.itemId);
});
document.addEventListener('mouseup', () => { dragItem = null; });

// Close
$('btn-close').addEventListener('click', () => bridge.emit('close'));
document.addEventListener('keydown', e => { if (e.key === 'Escape') bridge.emit('close'); });

// Util
const esc = s => (typeof s === 'string' ? s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;') : s);
