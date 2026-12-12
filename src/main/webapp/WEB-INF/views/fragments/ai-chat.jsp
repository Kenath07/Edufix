<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%-- AI ticket helper: small launcher on the landing page, opens a chat panel --%>
<div class="fixy" id="fixy-root" data-context="${pageContext.request.contextPath}">

    <section class="fixy-panel" id="fixy-panel" role="dialog" aria-labelledby="fixy-title" hidden>
        <header class="fixy-header">
            <span class="fixy-avatar" aria-hidden="true">
                <svg viewBox="0 0 32 32" width="22" height="22" role="presentation">
                    <rect x="6" y="9" width="20" height="15" rx="4.5" fill="#1C1B19"/>
                    <circle cx="12.6" cy="16" r="2.1" fill="#F6A81C"/>
                    <circle cx="19.4" cy="16" r="2.1" fill="#F6A81C"/>
                    <path d="M13.5 20.6h5" stroke="#F6A81C" stroke-width="1.6" stroke-linecap="round"/>
                    <path d="M16 9V6" stroke="#1C1B19" stroke-width="1.8" stroke-linecap="round"/>
                    <circle cx="16" cy="5" r="1.6" fill="#F26522"/>
                </svg>
            </span>
            <div class="fixy-head-text">
                <p class="fixy-name" id="fixy-title">Fixy <span class="fixy-badge">AI</span></p>
                <p class="fixy-state" id="fixy-state"><span class="fixy-dot" aria-hidden="true"></span> Ticket helper</p>
            </div>
            <button type="button" class="fixy-close" id="fixy-close" aria-label="Close the chat">
                <i class="fas fa-xmark" aria-hidden="true"></i>
            </button>
        </header>

        <div class="fixy-messages" id="fixy-messages" aria-live="polite"></div>

        <div class="fixy-chips-wrap">
            <p class="fixy-chips-title">Common questions</p>
            <div class="fixy-chips" id="fixy-chips"></div>
        </div>

        <form class="fixy-input-row" id="fixy-form" autocomplete="off">
            <label class="sr-only" for="fixy-input">Ask a question about your ticket</label>
            <input type="text" id="fixy-input" class="fixy-input" maxlength="1000"
                   placeholder="Ask about your ticket..." autocomplete="off">
            <button type="submit" class="fixy-send" id="fixy-send" aria-label="Send the question">
                <i class="fas fa-paper-plane" aria-hidden="true"></i>
            </button>
        </form>
    </section>

    <button type="button" class="fixy-launcher" id="fixy-launcher"
            aria-label="Open the AI ticket helper" aria-expanded="false" aria-controls="fixy-panel">
        <span class="fixy-launcher-icon" aria-hidden="true">
            <span class="fixy-heart" aria-hidden="true">
                <svg viewBox="0 0 24 22" width="17" height="16" role="presentation">
                    <path fill="#F26522"
                          d="M12 21C12 21 1 14.2 1 7.9C1 3.9 5.9 2.4 12 8.4C18.1 2.4 23 3.9 23 7.9C23 14.2 12 21 12 21Z"/>
                </svg>
            </span>
            <svg class="fixy-bot" viewBox="0 0 44 44" width="32" height="32" role="presentation">
                <rect x="4.5" y="20" width="3" height="7" rx="1.5" fill="#F6A81C"/>
                <rect x="36.5" y="20" width="3" height="7" rx="1.5" fill="#F6A81C"/>
                <rect x="7" y="14" width="30" height="21" rx="7" fill="#F6A81C"/>
                <ellipse class="fixy-eye" cx="16.8" cy="23.5" rx="2.4" ry="2.9" fill="#1C1B19"/>
                <ellipse class="fixy-eye fixy-eye--right" cx="27.2" cy="23.5" rx="2.4" ry="2.9" fill="#1C1B19"/>
                <path d="M18.6 29.6c1.4 1.6 4.8 1.6 6.2 0"
                      fill="none" stroke="#1C1B19" stroke-width="1.6" stroke-linecap="round"/>
            </svg>
        </span>
        <span class="fixy-launcher-text">Ask Fixy</span>
    </button>
</div>

<script>
    window.FIXY_CONFIG = {
        csrfHeader: '${_csrf != null ? _csrf.headerName : ""}',
        csrfToken: '${_csrf != null ? _csrf.token : ""}'
    };
</script>
<script src="${pageContext.request.contextPath}/js/chatbot.js?v=2"></script>
