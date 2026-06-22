'use strict';

(function() {
    var listEl = document.getElementById('interaction-list');
    var labelEl = document.getElementById('target-label');
    var container = document.getElementById('target-container');
    var eyeIcon = document.getElementById('eye-icon');
    var activeIndex = -1;

    function setTargetState(hasTarget, label) {
        if (hasTarget) {
            container.classList.add('has-target');
            if (label) {
                labelEl.textContent = label;
                labelEl.style.display = 'block';
            } else {
                labelEl.style.display = 'none';
            }
        } else {
            container.classList.remove('has-target');
            labelEl.style.display = 'none';
        }
    }

    function updateInteractions(interactions, hasValidTarget, primaryLabel) {
        listEl.innerHTML = '';
        if (!interactions || interactions.length === 0) {
            listEl.style.display = 'none';
            container.classList.remove('has-interactions');
            setTargetState(false, '');
            return;
        }
        listEl.style.display = 'block';
        container.classList.add('has-interactions');
        setTargetState(hasValidTarget, primaryLabel);
        interactions.forEach(function(item) {
            var div = document.createElement('div');
            div.className = 'interaction-item';
            div.dataset.index = item.index;
            div.textContent = item.label;
            div.addEventListener('mouseenter', function() {
                activeIndex = parseInt(this.dataset.index);
                document.querySelectorAll('.interaction-item').forEach(function(el) {
                    el.classList.remove('active');
                });
                this.classList.add('active');
            });
            div.addEventListener('mouseleave', function() {
                this.classList.remove('active');
                if (parseInt(this.dataset.index) === activeIndex) {
                    activeIndex = -1;
                }
            });
            div.addEventListener('click', function() {
                var idx = parseInt(this.dataset.index);
                bridge.emit('interact', idx);
            });
            listEl.appendChild(div);
        });
    }

    window.updateInteractions = updateInteractions;

    window.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
            bridge.emit('cancel');
        }
    });
})();
