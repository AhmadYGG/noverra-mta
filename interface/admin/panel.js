'use strict';

let myLevel = 0;
let players = [];
let logs = [];

const $ = id => document.getElementById(id);
const esc = s => (typeof s === 'string' ? s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;') : s);

// ── Metrics Chart ──

const MAX_POINTS = 120;
const metricData = { labels: [], values: [] };
let metricChart = null;
let metricsInitialized = false;

const initMetricsChart = () => {
    const ctx = $('metric-chart');
    if (!ctx) return;
    metricChart = new Chart(ctx, {
        type: 'line',
        data: {
            labels: metricData.labels,
            datasets: [{
                label: 'Players',
                data: metricData.values,
                borderColor: '#2a7de1',
                backgroundColor: 'rgba(42,125,225,0.1)',
                borderWidth: 2,
                fill: true,
                tension: 0.3,
                pointRadius: 0,
                pointHitRadius: 8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            animation: { duration: 200 },
            plugins: { legend: { display: false } },
            scales: {
                x: {
                    display: true,
                    grid: { color: 'rgba(255,255,255,0.04)' },
                    ticks: { color: '#555', font: { size: 9 }, maxTicksLimit: 12 }
                },
                y: {
                    display: true,
                    beginAtZero: true,
                    grid: { color: 'rgba(255,255,255,0.04)' },
                    ticks: { color: '#555', font: { size: 9 }, precision: 0 }
                }
            },
            interaction: { mode: 'nearest', axis: 'x', intersect: false }
        }
    });
};

const updateChart = () => {
    if (!metricChart) return;
    metricChart.update('none');
};

window.loadHistoricalStats = rows => {
    if (!rows || !rows.length) return;
    metricData.labels.length = 0;
    metricData.values.length = 0;
    rows.forEach(r => {
        const d = new Date((r.timestamp || 0) * 1000);
        const label = String(d.getHours()).padStart(2,'0') + ':' + String(d.getMinutes()).padStart(2,'0');
        metricData.labels.push(label);
        metricData.values.push(r.player_count || 0);
    });
    const peak = Math.max(...metricData.values);
    const peakEl = $('metric-peak');
    if (peakEl) peakEl.textContent = peak;
    if (metricData.values.length > 0) $('metric-current').textContent = metricData.values[metricData.values.length - 1];
    if (!metricChart) {
        if (!metricsInitialized) { metricsInitialized = true; initMetricsChart(); }
    } else {
        metricChart.update('none');
    }
};

window.addMetricPoint = count => {
    const now = new Date();
    const label = String(now.getHours()).padStart(2,'0') + ':' + String(now.getMinutes()).padStart(2,'0') + ':' + String(now.getSeconds()).padStart(2,'0');
    metricData.labels.push(label);
    metricData.values.push(count);
    if (metricData.labels.length > MAX_POINTS) {
        metricData.labels.shift();
        metricData.values.shift();
    }
    $('metric-current').textContent = count;
    const peak = Math.max(...metricData.values);
    const peakEl = $('metric-peak');
    if (peakEl) peakEl.textContent = peak;
    if (!metricChart) {
        if (!metricsInitialized) { metricsInitialized = true; initMetricsChart(); }
    } else {
        updateChart();
    }
};

// ── Action Dropdown ──

const ACTIONS = ['kick', 'ban', 'warn', 'mute', 'freeze', 'teleport'];

let activeDropdown = null;

const closeDropdown = () => {
    if (activeDropdown) {
        activeDropdown.remove();
        activeDropdown = null;
    }
};

const showDropdown = (e, cid, name) => {
    closeDropdown();
    const rect = e.target.getBoundingClientRect();
    const div = document.createElement('div');
    div.className = 'action-dropdown';
    div.style.top = (rect.bottom + 4) + 'px';
    div.style.left = rect.left + 'px';
    div.innerHTML =
        `<div class="ad-header">${esc(name)}</div>` +
        ACTIONS.map(a => {
            const cls = a === 'ban' || a === 'kick' ? 'danger' : a === 'warn' ? 'warn' : a === 'teleport' ? 'cyan' : a === 'freeze' ? 'purple' : 'info';
            return `<div class="ad-item ${cls}" data-action="${a}" data-cid="${cid}">${a.toUpperCase()}</div>`;
        }).join('');
    document.body.appendChild(div);
    activeDropdown = div;
    div.querySelectorAll('.ad-item').forEach(item => {
        item.addEventListener('click', () => {
            const action = item.dataset.action;
            const cid2 = parseInt(item.dataset.cid);
            closeDropdown();
            showActionModal(action, cid2);
        });
    });
};

document.addEventListener('click', e => {
    if (activeDropdown && !activeDropdown.contains(e.target) && !e.target.closest('.pn')) {
        closeDropdown();
    }
});

// ── Player List (client-side via getElementsByType) ──

window.updatePlayerList = data => {
    players = data || [];
    renderPlayers();
    $('player-count').textContent = `${players.length} online`;
    filterPlayers();
};

// ── Bridge update ──

window.onBridgeUpdate = data => {
    if (!data) return;
    myLevel = data.myLevel || 0;
    $('admin-badge').textContent = `Lv.${data.myLevel || 0} ${data.myRank || data.myName || ''}`;
    $('info-admin').textContent = `Lv.${data.myLevel || 0}`;

    const si = data.server;
    if (si) {
        const map = {
            'info-name': si.name || '-',
            'info-version': si.version || '-',
            'info-players': `${si.online || 0} / ${si.max || 0}`,
            'info-uptime': si.uptime || '-',
            'info-db': si.db || '-'
        };
        Object.keys(map).forEach(id => { const el = $(id); if (el) el.textContent = map[id]; });
    }
};

window.showLogs = data => {
    logs = data || [];
    renderLogs();
};

window.showToast = (msg, type) => {
    const el = document.createElement('div');
    el.className = `toast ${type || 'info'}`;
    el.textContent = msg;
    $('toast-container').appendChild(el);
    setTimeout(() => el.remove(), 2500);
};

// ── Render Players ──

const renderPlayers = () => {
    const tbody = $('players-body');
    tbody.innerHTML = '';
    players.forEach(p => {
        const tr = document.createElement('tr');
        tr.innerHTML =
            `<td><span class="pn" data-cid="${p.charId || p.id}">${esc(p.name || 'Unknown')}</span></td>` +
            `<td>${esc(p.account || '-')}</td>` +
            `<td>${p.ping || 0}</td>` +
            `<td>${p.adminLevel || 0}</td>`;
        tbody.appendChild(tr);
    });

    tbody.querySelectorAll('.pn').forEach(el => {
        el.addEventListener('click', e => {
            const cid = parseInt(el.dataset.cid);
            const name = el.textContent;
            showDropdown(e, cid, name);
        });
    });
};

// ── Filter ──

const filterPlayers = () => {
    const q = ($('search-input').value || '').toLowerCase();
    document.querySelectorAll('#players-body tr').forEach(row => {
        const name = row.querySelector('.pn');
        row.style.display = (!q || (name && name.textContent.toLowerCase().includes(q))) ? '' : 'none';
    });
};
$('search-input').addEventListener('keyup', filterPlayers);

// ── Action Modal ──

const showActionModal = (action, cid) => {
    const actionMap = { teleport: 'tp' };
    const serverAction = actionMap[action] || action;
    const isSevere = action === 'ban' || action === 'kick';
    showModal('Confirm Action',
        `<label class="text-xs text-gray">Action: <strong style="color:#fff">${action.toUpperCase()}</strong></label>
         <label class="text-xs text-gray mt-1">Target ID: #${cid}</label>
         <label class="text-xs text-gray mt-2">Reason:</label>
         <textarea id="modal-reason" placeholder="Enter reason..." class="mt-1"></textarea>`,
        [
            { text: 'Execute', cls: isSevere ? 'danger' : 'primary', cb: () => {
                const reason = $('modal-reason').value;
                bridge.emit('adminAction', JSON.stringify({ action: serverAction, targetId: cid, extra: { reason } }));
            }},
            { text: 'Cancel', cb: () => {} }
        ]
    );
};

// ── Logs ──

const renderLogs = () => {
    const container = $('logs-list');
    const filter = $('log-filter').value;
    container.innerHTML = '';
    const list = filter === 'all' ? logs : logs.filter(l => l.action === filter);
    list.forEach(l => {
        const div = document.createElement('div');
        div.className = 'le';
        div.innerHTML =
            `<span class="lt">[${esc(l.time || '-')}]</span><span class="la">${esc(l.admin || '-')}</span> <span class="lac">${esc(l.action || '-')}</span> <span class="ltg">${esc(l.target || '-')}</span> <span class="ld">${esc(l.detail || '')}</span>`;
        container.appendChild(div);
    });
};

$('log-filter').addEventListener('change', renderLogs);
$('btn-refresh-logs').addEventListener('click', () => bridge.emit('requestLogs'));

// ── Resources ──

let resources = [];

const renderResources = () => {
    const q = ($('res-search').value || '').toLowerCase();
    const tbody = $('resources-body');
    tbody.innerHTML = '';
    const filtered = !q ? resources : resources.filter(r => r.name.toLowerCase().includes(q));
    $('res-count').textContent = `${filtered.length} / ${resources.length} resources`;
    filtered.forEach(r => {
        const tr = document.createElement('tr');
        const stateClass = r.state === 'running' ? 'res-running' : r.state === 'starting' || r.state === 'stopping' ? 'res-transition' : 'res-stopped';
        const actions = r.current ? '<span class="res-core">CORE</span>' :
            `<div class="ac">${r.state === 'running'
                ? `<button class="btn warn" data-res="${esc(r.name)}" data-act="stop">STOP</button><button class="btn primary" data-res="${esc(r.name)}" data-act="restart">RESTART</button>`
                : `<button class="btn primary" data-res="${esc(r.name)}" data-act="start">START</button>`}</div>`;
        tr.innerHTML =
            `<td><span class="rn">${esc(r.name)}</span></td>` +
            `<td><span class="res-badge ${stateClass}">${r.state.toUpperCase()}</span></td>` +
            `<td>${esc(r.version)}</td>` +
            `<td>${esc(r.author)}</td>` +
            `<td>${actions}</td>`;
        tbody.appendChild(tr);
    });
    tbody.querySelectorAll('[data-res]').forEach(btn => {
        btn.addEventListener('click', () => {
            const res = btn.dataset.res;
            const act = btn.dataset.act;
            bridge.emit('resourceAction', res, act);
        });
    });
};

$('res-search').addEventListener('keyup', renderResources);
$('btn-refresh-resources').addEventListener('click', () => bridge.emit('requestResources'));

window.loadResources = data => {
    resources = data || [];
    renderResources();
};

// ── Bans ──

let bans = [];
let banTotal = 0;
let banPage = 1;

const renderBans = () => {
    const tbody = $('bans-body');
    tbody.innerHTML = '';
    $('ban-count').textContent = `${bans.length} / ${banTotal} bans`;
    bans.forEach(b => {
        const tr = document.createElement('tr');
        const dateStr = b.ban_date ? new Date(b.ban_date * 1000).toLocaleDateString() : '-';
        const expiresStr = b.expires_at && b.expires_at > 0 ? new Date(b.expires_at * 1000).toLocaleDateString() : 'Permanent';
        const canUnban = myLevel >= 50;
        tr.innerHTML =
            `<td>#${b.id}</td>` +
            `<td>${esc(b.account_id ? '#' + b.account_id : '-')}</td>` +
            `<td>${esc(b.ip)}</td>` +
            `<td><span class="mono">${esc(b.serial)}</span></td>` +
            `<td>${esc(b.admin_name)}</td>` +
            `<td>${esc(b.reason)}</td>` +
            `<td>${dateStr}</td>` +
            `<td>${expiresStr}</td>` +
            `<td>${canUnban ? `<button class="btn warn" data-ban-id="${b.id}" data-ban-reason="${esc(b.reason)}">UNBAN</button>` : '-'}</td>`;
        tbody.appendChild(tr);
    });
    tbody.querySelectorAll('[data-ban-id]').forEach(btn => {
        btn.addEventListener('click', () => {
            const banId = parseInt(btn.dataset.banId);
            const banReason = btn.dataset.banReason || '';
            const reason = prompt(`Unban #${banId} (${banReason})? Reason:`, 'Appealed');
            if (reason !== null) {
                bridge.emit('unban', banId, reason || 'Appealed');
            }
        });
    });
};

$('ban-search').addEventListener('keyup', () => {
    banPage = 1;
    bridge.emit('requestBans', $('ban-search').value, banPage);
});

$('btn-refresh-bans').addEventListener('click', () => {
    bridge.emit('requestBans', $('ban-search').value, banPage);
});

window.loadBans = (data, total) => {
    bans = data || [];
    banTotal = total || 0;
    renderBans();
};

// ── Tabs ──

document.querySelectorAll('.tab').forEach(tab => {
    tab.addEventListener('click', () => {
        document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
        document.querySelectorAll('.tab-content').forEach(tc => tc.classList.remove('active'));
        tab.classList.add('active');
        const name = tab.dataset.tab;
        const tc = $(`tab-${name}`);
        if (tc) tc.classList.add('active');
        if (name === 'logs') bridge.emit('requestLogs');
        if (name === 'resources') bridge.emit('requestResources');
        if (name === 'bans') bridge.emit('requestBans', '', 1);
    });
});

// ── Close ──

$('btn-close').addEventListener('click', () => bridge.emit('close'));
document.addEventListener('keydown', e => { if (e.key === 'Escape') bridge.emit('close'); });

// ── Announce ──

const annColors = { r: 255, g: 215, b: 0 };
let annPrefix = '[ANNOUNCEMENT]';

const updateAnnouncePreview = () => {
    const msg = $('announce-msg').value;
    const preview = $('announce-preview');
    if (!msg) {
        preview.innerHTML = '<span style="color:#555">Preview will appear here...</span>';
        return;
    }
    const prefixHtml = annPrefix ? `<span style="color:rgb(${annColors.r},${annColors.g},${annColors.b})">${esc(annPrefix)}</span> ` : '';
    preview.innerHTML = prefixHtml + `<span style="color:rgb(${annColors.r},${annColors.g},${annColors.b})">${esc(msg)}</span>`;
    $('announce-chars').textContent = msg.length;
};

$('announce-msg').addEventListener('input', updateAnnouncePreview);

document.querySelectorAll('#announce-colors .ac-swatch').forEach(el => {
    el.addEventListener('click', () => {
        document.querySelectorAll('#announce-colors .ac-swatch').forEach(s => s.classList.remove('active'));
        el.classList.add('active');
        annColors.r = parseInt(el.dataset.r);
        annColors.g = parseInt(el.dataset.g);
        annColors.b = parseInt(el.dataset.b);
        updateAnnouncePreview();
    });
});
// Default: select gold
document.querySelector('#announce-colors .ac-swatch[data-r="255"][data-g="215"]')?.classList.add('active');

document.querySelectorAll('#announce-prefixes .ap-item').forEach(el => {
    el.addEventListener('click', () => {
        document.querySelectorAll('#announce-prefixes .ap-item').forEach(s => s.classList.remove('active'));
        el.classList.add('active');
        annPrefix = el.dataset.prefix;
        updateAnnouncePreview();
    });
});

$('btn-announce-send').addEventListener('click', () => {
    const msg = $('announce-msg').value.trim();
    if (!msg) { showToast('Enter a message.', 'error'); return; }
    bridge.emit('announce', JSON.stringify({
        msg: msg,
        r: annColors.r,
        g: annColors.g,
        b: annColors.b,
        prefix: annPrefix
    }));
    $('announce-msg').value = '';
    updateAnnouncePreview();
    showToast('Announcement sent.', 'success');
});

// ── Modal ──

const showModal = (title, body, buttons) => {
    $('modal-title').textContent = title;
    $('modal-body').innerHTML = body;
    const btns = $('modal-buttons');
    btns.innerHTML = '';
    buttons.forEach(({ text, cls = '', cb }) => {
        const el = document.createElement('button');
        el.className = `btn ${cls}`;
        el.textContent = text;
        el.addEventListener('click', () => { cb(); closeModal(); });
        btns.appendChild(el);
    });
    $('modal-overlay').style.display = 'flex';
};
const closeModal = () => { $('modal-overlay').style.display = 'none'; };
