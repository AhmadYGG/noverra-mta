'use strict';
const $ = id => document.getElementById(id);

window.onBridgeUpdate = function(data) {
    data = data || {};
    const hp = Math.min(100, Math.max(0, data.hp || 0));
    const arm = Math.min(100, Math.max(0, data.armor || 0));
    const hng = Math.min(100, Math.max(0, data.hunger || 100));
    const thr = Math.min(100, Math.max(0, data.thirst || 100));
    const cash = data.cash || 0;
    const bank = data.bank || 0;

    $('health-fill').style.width = hp + '%';
    $('health-val').textContent = Math.floor(hp);
    $('armor-fill').style.width = arm + '%';
    $('armor-val').textContent = Math.floor(arm);
    $('hunger-fill').style.width = hng + '%';
    $('hunger-val').textContent = Math.floor(hng);
    $('thirst-fill').style.width = thr + '%';
    $('thirst-val').textContent = Math.floor(thr);

    $('cash').textContent = '$' + fmt(cash);
    $('bank').textContent = 'BANK $' + fmt(bank);

    if (data.voice) {
        $('voice').classList.remove('hidden');
    } else {
        $('voice').classList.add('hidden');
    }

    if (data.speed) {
        $('speed').textContent = data.speed + ' KM/H';
        $('speed').classList.remove('hidden');
    } else {
        $('speed').classList.add('hidden');
    }
};

function fmt(n) {
    n = Math.floor(n);
    return n.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
}
