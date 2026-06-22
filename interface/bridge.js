/**
 * Bridge.js — Bidirectional Lua ↔ CEF sync
 * Included by every CEF HTML file.
 * Relies on window.__bridgeMap injected by Lua via Bridge.inject()
 */
(function() {
    'use strict';

    const _pending = {};
    let _seq = 0;

    window.bridge = {
        /**
         * Send action to Lua/Server
         * @param {string} action - Action name matching __bridgeMap
         * @param {...*} args - Arguments
         */
        emit(action, ...args) {
            const map = window.__bridgeMap;
            const entry = map && map[action];
            if (!entry) {
                console.warn('[Bridge] No mapping for:', action);
                return;
            }
            if (entry === 'close') {
                document.body.style.display = 'none';
                window.location = 'about:blank';
                return;
            }
            if (entry.server) {
                triggerLatentServerEvent(entry.server, 5000, true, ...args);
            } else if (entry.client) {
                triggerEvent(entry.client, localPlayer, ...args);
            } else if (entry.native && typeof window[entry.native] === 'function') {
                window[entry.native](...args);
            }
        },

        /**
         * Request data from server with callback
         * @param {string} action - Action name
         * @param {Function} [callback] - Called with response data
         * @param {...*} args - Arguments
         */
        request(action, callback, ...args) {
            const id = ++_seq;
            if (callback) _pending[id] = callback;
            this.emit(action, id, ...args);
        },

        /**
         * Resolve a pending request (called from Lua)
         * @param {number} id - Request ID
         * @param {*} data - Response data
         */
        resolve(id, data) {
            const cb = _pending[id];
            if (cb) { cb(data); delete _pending[id]; }
        }
    };

    // Legacy compatibility
    window.cmd = function() { window.bridge.emit(...arguments); };

    // Default no-ops — override per-system
    window.onBridgeUpdate = data => {};
    window.onBridgeNotify = (type, msg) => {};

})();
