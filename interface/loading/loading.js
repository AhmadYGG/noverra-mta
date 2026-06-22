'use strict';
(function() {
    var tipIdx = 0, tipTimer = null;

    var TIPS = [
        'Gunakan /help untuk melihat daftar perintah yang tersedia.',
        'Hormati sesama pemain — toxic behavior tidak ditoleransi.',
        'Dilarang menggunakan cheat, modifikasi ilegal, atau exploit.',
        'Gunakan /report jika membutuhkan bantuan staff.',
        'Roleplay dengan baik — ikuti peraturan server.',
        'Setiap karakter memiliki latar belakang cerita masing-masing.',
        'Jangan menggunakan bug untuk keuntungan pribadi.',
        'Perhatikan lingkungan sekitar — hindari metagaming.',
        'Bangun interaksi sesama pemain untuk pengalaman bermain yang lebih seru.',
        'Bergabunglah dengan Discord kami untuk info terbaru!'
    ];

    /* ── Video Background ── */
    function initVideo() {
        var video = document.getElementById('bg-video');
        try {
            video.src = 'loading_bg.mp4';
            video.addEventListener('canplay', function() {
                video.classList.add('visible');
                document.getElementById('bg-canvas').classList.add('hidden');
            });
            video.addEventListener('error', function() {
                tryYouTube();
            });
            video.load();
        } catch(e) {
            tryYouTube();
        }
    }

    function tryYouTube() {
        var wrap = document.getElementById('bg-youtube-wrap');
        var container = document.getElementById('bg-youtube');
        try {
            var iframe = document.createElement('iframe');
            iframe.src = 'https://www.youtube.com/embed/dQw4w9WgXcQ?autoplay=1&mute=1&loop=1&playlist=dQw4w9WgXcQ&controls=0&showinfo=0&modestbranding=1&iv_load_policy=3&rel=0';
            iframe.allow = 'autoplay; encrypted-media';
            iframe.setAttribute('tabindex', '-1');
            container.appendChild(iframe);
            wrap.classList.add('visible');
            document.getElementById('bg-canvas').classList.add('hidden');
        } catch(e) {}
    }

    /* ── Tip Rotator ── */
    function rotateTip() {
        var el = document.getElementById('tips-text');
        if (!el || TIPS.length === 0) return;
        el.style.opacity = '0';
        setTimeout(function() {
            el.textContent = TIPS[tipIdx % TIPS.length];
            el.style.opacity = '1';
            tipIdx = (tipIdx + 1) % TIPS.length;
        }, 600);
    }

    function startTips() {
        rotateTip();
        tipTimer = setInterval(rotateTip, 8000);
    }

    /* ── Social Links ── */
    function initSocial() {
        document.querySelectorAll('.social-link').forEach(function(el) {
            el.addEventListener('click', function(e) {
                e.preventDefault();
                var url = this.getAttribute('data-href');
                if (url && typeof triggerOpenURL === 'function') {
                    triggerOpenURL(url);
                } else if (url) {
                    window.open(url, '_blank');
                }
            });
        });
    }

    /* ── Public API called from Lua ── */
    function setProgress(pct, text) {
        var fill = document.getElementById('progress-fill');
        var status = document.getElementById('status-text');
        if (fill) fill.style.width = Math.min(pct, 100) + '%';
        if (status && text) status.textContent = text;
        if (!tipTimer && pct > 10) startTips();
    }

    function fadeOut() {
        document.body.classList.add('fade-out');
        if (tipTimer) { clearInterval(tipTimer); tipTimer = null; }
        var video = document.getElementById('bg-video');
        if (video) { video.pause(); video.src = ''; }
    }

    window.setProgress = setProgress;
    window.fadeOut = fadeOut;

    document.addEventListener('DOMContentLoaded', function() {
        setProgress(0, 'Initializing...');
        initVideo();
        initSocial();
    });
})();