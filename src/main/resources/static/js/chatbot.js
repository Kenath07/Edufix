/* Fixy: the AI ticket helper on the landing page */
(function () {
    'use strict';

    var root = document.getElementById('fixy-root');
    if (!root) return;

    var contextPath = root.getAttribute('data-context') || '';
    var panel = document.getElementById('fixy-panel');
    var launcher = document.getElementById('fixy-launcher');
    var closeBtn = document.getElementById('fixy-close');
    var messages = document.getElementById('fixy-messages');
    var chipsWrap = document.getElementById('fixy-chips');
    var form = document.getElementById('fixy-form');
    var input = document.getElementById('fixy-input');
    var sendBtn = document.getElementById('fixy-send');
    var state = document.getElementById('fixy-state');

    var history = [];
    var busy = false;
    var started = false;

    // Small Fixy face for the bot avatar in the message list
    var BOT_ICON = '<svg viewBox="0 0 44 44" width="17" height="17" aria-hidden="true" focusable="false">' +
        '<rect x="4.5" y="20" width="3" height="7" rx="1.5" fill="#F6A81C"/>' +
        '<rect x="36.5" y="20" width="3" height="7" rx="1.5" fill="#F6A81C"/>' +
        '<rect x="7" y="14" width="30" height="21" rx="7" fill="#F6A81C"/>' +
        '<ellipse cx="16.8" cy="23.5" rx="2.4" ry="2.9" fill="#1C1B19"/>' +
        '<ellipse cx="27.2" cy="23.5" rx="2.4" ry="2.9" fill="#1C1B19"/>' +
        '<path d="M18.6 29.6c1.4 1.6 4.8 1.6 6.2 0" fill="none" stroke="#1C1B19" ' +
        'stroke-width="1.6" stroke-linecap="round"/>' +
        '</svg>';

    var FAQS = [
        'How do I create a ticket?',
        'How do I check my ticket status?',
        'What are the ticket categories?',
        'What do the priorities mean?',
        'How long does a ticket take?',
        'Can I attach a file to a ticket?',
        'I forgot my password. What can I do?',
        'Who can see my ticket?'
    ];

    function greeting() {
        var hour = new Date().getHours();
        if (hour < 12) return 'Good morning';
        if (hour < 17) return 'Good afternoon';
        return 'Good evening';
    }

    function scrollToEnd() {
        messages.scrollTop = messages.scrollHeight;
    }

    function addMessage(text, who) {
        var row = document.createElement('div');
        row.className = 'fixy-msg fixy-msg--' + who;

        if (who === 'bot') {
            var avatar = document.createElement('span');
            avatar.className = 'fixy-msg-avatar';
            avatar.setAttribute('aria-hidden', 'true');
            avatar.innerHTML = BOT_ICON;
            row.appendChild(avatar);
        }

        var bubble = document.createElement('div');
        bubble.className = 'fixy-bubble';
        bubble.textContent = text;
        row.appendChild(bubble);

        messages.appendChild(row);
        scrollToEnd();
    }

    function showTyping() {
        var row = document.createElement('div');
        row.className = 'fixy-msg fixy-msg--bot';
        row.id = 'fixy-typing';
        row.innerHTML = '<span class="fixy-msg-avatar" aria-hidden="true">' + BOT_ICON + '</span>' +
            '<div class="fixy-bubble fixy-typing">' +
            '<span></span><span></span><span></span></div>';
        messages.appendChild(row);
        scrollToEnd();
    }

    function hideTyping() {
        var row = document.getElementById('fixy-typing');
        if (row) row.remove();
    }

    function buildChips() {
        FAQS.forEach(function (question) {
            var chip = document.createElement('button');
            chip.type = 'button';
            chip.className = 'fixy-chip';
            chip.textContent = question;
            chip.addEventListener('click', function () {
                ask(question);
            });
            chipsWrap.appendChild(chip);
        });
    }

    function setBusy(value) {
        busy = value;
        sendBtn.disabled = value;
        input.disabled = value;
        if (value) {
            state.textContent = 'Typing...';
        } else {
            state.innerHTML = '<span class="fixy-dot" aria-hidden="true"></span> Ticket helper';
        }
    }

    function ask(text) {
        var question = (text || input.value || '').trim();
        if (!question || busy) return;

        input.value = '';
        addMessage(question, 'user');
        history.push({ role: 'user', content: question });

        if (history.length > 10) {
            history = history.slice(history.length - 10);
        }

        setBusy(true);
        showTyping();

        var headers = { 'Content-Type': 'application/json' };
        var config = window.FIXY_CONFIG || {};
        if (config.csrfHeader && config.csrfToken) {
            headers[config.csrfHeader] = config.csrfToken;
        }

        fetch(contextPath + '/api/ai/chat', {
            method: 'POST',
            headers: headers,
            credentials: 'same-origin',
            body: JSON.stringify({ messages: history })
        })
            .then(function (response) {
                return response.json().catch(function () {
                    return { reply: 'Sorry, I cannot answer right now. Please try again.' };
                });
            })
            .then(function (data) {
                hideTyping();
                var reply = (data && data.reply) ? data.reply : 'Sorry, I cannot answer right now. Please try again.';
                addMessage(reply, 'bot');
                history.push({ role: 'assistant', content: reply });
            })
            .catch(function () {
                hideTyping();
                addMessage('Sorry, I could not reach the helper. Check your connection and try again.', 'bot');
            })
            .then(function () {
                setBusy(false);
                input.focus();
            });
    }

    function openPanel() {
        panel.hidden = false;
        launcher.setAttribute('aria-expanded', 'true');

        if (!started) {
            started = true;
            var name = greeting();
            addMessage(name + '! I am Fixy, the AI ticket helper of EduFix. Ask me anything about your ticket, or tap a common question below.', 'bot');
        }

        setTimeout(function () { input.focus(); }, 60);
    }

    function closePanel() {
        panel.hidden = true;
        launcher.setAttribute('aria-expanded', 'false');
        launcher.focus();
    }

    launcher.addEventListener('click', function () {
        if (panel.hidden) {
            openPanel();
        } else {
            closePanel();
        }
    });

    closeBtn.addEventListener('click', closePanel);

    document.addEventListener('keydown', function (event) {
        if (event.key === 'Escape' && !panel.hidden) {
            closePanel();
        }
    });

    form.addEventListener('submit', function (event) {
        event.preventDefault();
        ask(input.value);
    });

    buildChips();
})();
