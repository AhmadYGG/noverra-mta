'use strict';

let items = [];

const $ = id => document.getElementById(id);
const esc = s => (typeof s === 'string' ? s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;') : s);

// ── Window bridge ──

window.showItems = data => {
  items = data || [];
  renderItems();
};

// ── Render ──

const renderItems = () => {
  const grid = $('items-grid');
  grid.innerHTML = '';
  const activeCat = document.querySelector('.tab.active')?.dataset.cat || 'all';
  const filtered = activeCat === 'all' ? items : items.filter(it => it.category === activeCat);
  filtered.forEach(item => {
    const card = document.createElement('div');
    card.className = 'item-card';
    card.innerHTML =
      `<div class="iname">${esc(item.name)}</div>
       <div class="icat">${item.category}</div>
       <div class="iprice">$${(item.price || 0).toLocaleString()}</div>
       <button class="btn btn-sm btn-primary mt-1" data-id="${item.id}">Buy</button>`;
    card.querySelector('button').addEventListener('click', e => {
      e.stopPropagation();
      showBuyModal(item);
    });
    grid.appendChild(card);
  });
  if (!filtered.length) grid.innerHTML = '<div class="text-gray text-center p-4" style="grid-column:1/-1">No items in this category.</div>';
};

// ── Buy Modal ──

const showBuyModal = item => {
  const cat = item.category === 'clothing' ? 'Clothing' : item.category === 'vehicle' ? 'Vehicle' : '-';
  let html =
    `<div class="buy-info"><span class="bil">Item</span><span class="biv">${esc(item.name)}</span></div>
     <div class="buy-info"><span class="bil">Category</span><span class="biv">${cat}</span></div>
     <div class="buy-info"><span class="bil">Price</span><span class="biv text-cyan">$${(item.price || 0).toLocaleString()}</span></div>`;
  if (item.category === 'vehicle') html += `<div class="buy-info"><span class="bil">Model</span><span class="biv">${item.model || '-'}</span></div>`;
  showModal('Confirm Purchase', html, [
    { text: 'Buy Now', cls: 'btn-primary', cb: () => bridge.emit('buy', item.id) },
    { text: 'Cancel', cb: () => {} }
  ]);
};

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

// ── Tabs ──

document.querySelectorAll('.tab').forEach(tab => {
  tab.addEventListener('click', () => {
    document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
    tab.classList.add('active');
    renderItems();
  });
});

// ── Close ──

$('btn-close').addEventListener('click', () => bridge.emit('close'));
document.addEventListener('keydown', e => { if (e.key === 'Escape') bridge.emit('close'); });
