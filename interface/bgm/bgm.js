'use strict';
(function() {
    var panel = document.getElementById('bgm-panel');
    var toggle = document.getElementById('bgm-toggle');
    var volumeSlider = document.getElementById('bgm-volume');
    var volLabel = document.getElementById('bgm-vol-label');
    var title = document.getElementById('bgm-title');
    var progressFill = document.getElementById('bgm-progress-fill');
    var audioEl = document.getElementById('bgm-audio');

    var playing = false;
    var currentVol = 60;
    var bgmSource = null; /* 'webaudio' or 'file' */

    /* ── Web Audio API ambient engine (always available) ── */
    var ctx = null, masterGain = null, nodes = [];
    var modTime = 0, modId = null;

    function initWebAudio() {
        try {
            ctx = new (window.AudioContext || window.webkitAudioContext)();
            masterGain = ctx.createGain();
            masterGain.gain.value = currentVol / 100;
            masterGain.connect(ctx.destination);

            /* Rich pad: 7 oscillators across chord voicings */
            var chord = [65.41, 82.41, 98, 110, 130.81, 164.81, 196]; /* Cmaj7 voicing */
            for (var i = 0; i < chord.length; i++) {
                var osc = ctx.createOscillator();
                var gain = ctx.createGain();
                osc.type = i < 3 ? 'sine' : 'triangle';
                osc.frequency.value = chord[i];
                gain.gain.value = 0.08 + Math.random() * 0.06;
                osc.connect(gain);
                gain.connect(masterGain);
                osc.start(0);
                nodes.push({ osc: osc, gain: gain, baseGain: gain.gain.value, freq: chord[i], phase: Math.random() * 6.28 });
            }
            bgmSource = 'webaudio';
            modulate();
            return true;
        } catch(e) { return false; }
    }

    function modulate() {
        modTime += 0.016;
        for (var i = 0; i < nodes.length; i++) {
            var n = nodes[i];
            n.gain.gain.value = n.baseGain * (0.5 + 0.5 * Math.sin(modTime * (0.15 + i * 0.04) + n.phase));
            n.osc.frequency.value = n.freq + Math.sin(modTime * 0.05 + n.phase) * 0.5;
        }
        modId = requestAnimationFrame(modulate);
    }

    function stopWebAudio() {
        if (modId) { cancelAnimationFrame(modId); modId = null; }
        for (var i = 0; i < nodes.length; i++) {
            try { nodes[i].osc.stop(); } catch(e) {}
        }
        nodes = [];
        if (ctx && ctx.state !== 'closed') { ctx.close(); ctx = null; }
        bgmSource = null;
    }

    function setMasterVol(v) {
        if (masterGain) masterGain.gain.value = v / 100;
        if (audioEl) audioEl.volume = v / 100;
    }

    /* ── Fallback: HTML5 audio for MP3 files ── */
    var TRACKS = [
        { file: 'bgm_track01.mp3', name: 'Main Theme' },
        { file: 'bgm_track02.mp3', name: 'City Streets' },
        { file: 'bgm_track03.mp3', name: 'Night Drive' }
    ];
    var trackIdx = -1;
    var fileMode = false; /* true if any audio file loaded successfully */

    function tryLoadFile(idx) {
        if (idx < 0 || idx >= TRACKS.length) return false;
        trackIdx = idx;
        var t = TRACKS[trackIdx];
        audioEl.src = t.file;
        title.textContent = t.name;
        audioEl.load();
        audioEl.play().then(function() {
            fileMode = true;
            if (bgmSource === 'webaudio') stopWebAudio();
            bgmSource = 'file';
            playing = true;
            toggle.textContent = '❚❚';
        }).catch(function() {
            /* File not found → stay on webaudio */
            if (!fileMode) title.textContent = 'Ambient';
        });
        return true;
    }

    function nextTrack() {
        var next = (trackIdx + 1) % TRACKS.length;
        tryLoadFile(next);
    }

    /* ── Controls ── */
    function play() {
        if (bgmSource === 'file') {
            audioEl.play().catch(function(){});
        }
        playing = true;
        toggle.textContent = '❚❚';
    }

    function pause() {
        if (bgmSource === 'file') audioEl.pause();
        playing = false;
        toggle.textContent = '▶';
    }

    function togglePlay() {
        if (playing) pause(); else play();
    }

    var volSaveTimer = null;
    function setVolume(val) {
        currentVol = Math.max(0, Math.min(100, val));
        volumeSlider.value = currentVol;
        volLabel.textContent = currentVol + '%';
        setMasterVol(currentVol);
        if (volSaveTimer) clearTimeout(volSaveTimer);
        volSaveTimer = setTimeout(function() {
            if (typeof triggerEvent === 'function') {
                triggerEvent('core:bgm-volume', localPlayer, currentVol);
            }
        }, 300);
    }

    /* ── Audio element events ── */
    audioEl.addEventListener('ended', function() {
        if (fileMode) nextTrack();
    });

    audioEl.addEventListener('timeupdate', function() {
        if (audioEl.duration > 0) {
            progressFill.style.width = ((audioEl.currentTime / audioEl.duration) * 100) + '%';
        }
    });

    audioEl.addEventListener('loadedmetadata', function() {
        progressFill.style.width = '0%';
    });

    /* ── Drag ── */
    var dragging = false, offX = 0, offY = 0;
    var header = document.getElementById('bgm-header');

    header.addEventListener('mousedown', function(e) {
        dragging = true;
        var rect = panel.getBoundingClientRect();
        offX = e.clientX - rect.left;
        offY = e.clientY - rect.top;
        e.preventDefault();
    });

    document.addEventListener('mousemove', function(e) {
        if (!dragging) return;
        var x = Math.max(0, Math.min(window.innerWidth - panel.offsetWidth, e.clientX - offX));
        var y = Math.max(0, Math.min(window.innerHeight - panel.offsetHeight, e.clientY - offY));
        panel.style.left = x + 'px';
        panel.style.top = y + 'px';
        panel.style.bottom = 'auto';
    });

    document.addEventListener('mouseup', function() { dragging = false; });

    /* ── DOM Events ── */
    toggle.addEventListener('click', togglePlay);
    volumeSlider.addEventListener('input', function() { setVolume(this.value); });

    /* ── Public API called from Lua ── */
    window.setVolume = function(v) { setVolume(v); };
    window.getVolume = function() { return currentVol; };
    window.isPlaying = function() { return playing; };
    window.togglePlayback = function() { togglePlay(); };

    /* ── Init ── */
    document.addEventListener('DOMContentLoaded', function() {
        if (!initWebAudio()) {
            title.textContent = 'Audio unavailable';
            return;
        }
        title.textContent = 'Ambient';
        setVolume(60);
        playing = true;
        toggle.textContent = '❚❚';
        /* Try first track file; if missing, stays on Web Audio */
        tryLoadFile(0);
    });
})();