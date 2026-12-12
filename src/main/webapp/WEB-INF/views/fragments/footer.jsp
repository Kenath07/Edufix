<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<footer class="mt-auto border-t border-[#E6DFD3] dark:border-[#332E26] bg-white dark:bg-[#1A1713]">
    <div class="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 py-10">
        <div class="grid grid-cols-1 md:grid-cols-4 gap-8">
            <div class="md:col-span-2">
                <div class="flex items-center gap-2.5 mb-3">
                    <svg width="22" height="22" viewBox="0 0 26 26" aria-hidden="true">
                        <path d="M3.5 5 H22.5 A2.5 2.5 0 0 1 25 7.5 V10.2 A2.8 2.8 0 0 0 25 15.8 V18.5 A2.5 2.5 0 0 1 22.5 21 H3.5 A2.5 2.5 0 0 1 1 18.5 V15.8 A2.8 2.8 0 0 1 1 10.2 V7.5 A2.5 2.5 0 0 1 3.5 5 Z"
                              fill="#F6A81C"/>
                        <path d="M7.4 13 L10.9 16.4 L18.4 8.6"
                              fill="none" stroke="#1C1B19" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
                    </svg>
                    <span class="font-display text-base font-extrabold text-[#1C1B19] dark:text-[#F5F1E8]">EduFix</span>
                </div>
                <p class="text-sm text-[#6B6459] dark:text-[#B7AE9F] max-w-md leading-relaxed">
                    A support desk for university students. Send a ticket, track the answer, and get help from the right team.
                </p>
            </div>

            <div>
                <h4 class="font-display text-sm font-bold text-[#1C1B19] dark:text-[#F5F1E8] mb-3">Pages</h4>
                <ul class="space-y-2 text-sm text-[#6B6459] dark:text-[#B7AE9F]">
                    <li><a href="${pageContext.request.contextPath}/" class="hover:text-[#1C1B19] dark:hover:text-white">Home</a></li>
                    <li><a href="${pageContext.request.contextPath}/lectures" class="hover:text-[#1C1B19] dark:hover:text-white">Lectures</a></li>
                    <c:choose>
                        <c:when test="${not empty pageContext.request.userPrincipal}">
                            <li><a href="${pageContext.request.contextPath}/tickets/create" class="hover:text-[#1C1B19] dark:hover:text-white">New ticket</a></li>
                            <li><a href="${pageContext.request.contextPath}/tickets" class="hover:text-[#1C1B19] dark:hover:text-white">My tickets</a></li>
                            <li><a href="${pageContext.request.contextPath}/dashboard" class="hover:text-[#1C1B19] dark:hover:text-white">Dashboard</a></li>
                        </c:when>
                        <c:otherwise>
                            <li><a href="${pageContext.request.contextPath}/login" class="hover:text-[#1C1B19] dark:hover:text-white">Sign in</a></li>
                            <li><a href="${pageContext.request.contextPath}/register" class="hover:text-[#1C1B19] dark:hover:text-white">Create account</a></li>
                        </c:otherwise>
                    </c:choose>
                    <li><a href="${pageContext.request.contextPath}/faq" class="hover:text-[#1C1B19] dark:hover:text-white">Help</a></li>
                </ul>
            </div>

            <div>
                <h4 class="font-display text-sm font-bold text-[#1C1B19] dark:text-[#F5F1E8] mb-3">Contact</h4>
                <ul class="space-y-2 text-sm text-[#6B6459] dark:text-[#B7AE9F]">
                    <li class="flex items-center"><i class="fas fa-envelope mr-2 text-[#948C7E]"></i> support@edufix.lk</li>
                    <li class="flex items-center"><i class="fas fa-clock mr-2 text-[#948C7E]"></i> Open 24 hours</li>
                    <li class="flex items-center"><i class="fas fa-location-dot mr-2 text-[#948C7E]"></i> Colombo, Sri Lanka</li>
                </ul>
            </div>
        </div>

        <div class="border-t border-[#E6DFD3] dark:border-[#332E26] mt-8 pt-6 flex flex-col sm:flex-row justify-between items-center text-xs text-[#948C7E] gap-2">
            <p>&copy; 2026 EduFix. All rights reserved.</p>
            <p>Support for students, lecturers and staff</p>
        </div>
    </div>
</footer>

<!-- Theme change mask: the new background sweeps in row by row -->
<div class="theme-mask" aria-hidden="true">
    <div style="--i: 0;"></div>
    <div style="--i: 1;"></div>
    <div style="--i: 2;"></div>
    <div style="--i: 3;"></div>
    <div style="--i: 4;"></div>
    <div style="--i: 5;"></div>
    <div style="--i: 6;"></div>
    <div style="--i: 7;"></div>
    <div style="--i: 8;"></div>
    <div style="--i: 9;"></div>
    <div style="--i: 10;"></div>
    <div style="--i: 11;"></div>
    <div style="--i: 12;"></div>
    <div style="--i: 11;"></div>
    <div style="--i: 10;"></div>
    <div style="--i: 9;"></div>
    <div style="--i: 8;"></div>
    <div style="--i: 7;"></div>
    <div style="--i: 6;"></div>
    <div style="--i: 5;"></div>
    <div style="--i: 4;"></div>
    <div style="--i: 3;"></div>
    <div style="--i: 2;"></div>
    <div style="--i: 1;"></div>
    <div style="--i: 0;"></div>
</div>

<script>
    // Theme toggle: the mask sweeps in, the theme flips, the mask fades out
    (function () {
        var root = document.documentElement;
        var toggleBtn = document.getElementById('theme-toggle');
        var mask = document.querySelector('.theme-mask');
        var reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        var busy = false;

        function applyTheme(isDark) {
            root.classList.toggle('dark', isDark);
            try {
                localStorage.setItem('edufix-theme', isDark ? 'dark' : 'light');
            } catch (e) {}
        }

        if (toggleBtn) {
            toggleBtn.addEventListener('click', function () {
                var nextDark = !root.classList.contains('dark');

                if (!mask || reduceMotion || busy) {
                    applyTheme(nextDark);
                    return;
                }

                busy = true;
                mask.style.setProperty('--theme-mask-color', nextDark ? '#14120F' : '#FAF7F1');
                mask.classList.add('is-active');

                // The last row starts at 240ms and takes 300ms, so flip at 420ms
                setTimeout(function () {
                    applyTheme(nextDark);
                    mask.classList.add('is-fading');

                    setTimeout(function () {
                        mask.classList.add('is-resetting');
                        mask.classList.remove('is-active', 'is-fading');
                        void mask.offsetWidth;
                        mask.classList.remove('is-resetting');
                        busy = false;
                    }, 260);
                }, 420);
            });
        }
    })();

    // Mobile menu
    const mobileMenuBtn = document.getElementById('mobile-menu-button');
    if (mobileMenuBtn) {
        mobileMenuBtn.addEventListener('click', function () {
            const menu = document.getElementById('mobile-menu');
            if (menu) menu.classList.toggle('hidden');
        });
    }

    // Dropdown menus
    document.querySelectorAll('.dropdown > button').forEach(function (button) {
        button.addEventListener('click', function (e) {
            e.stopPropagation();
            const currentMenu = this.nextElementSibling;
            document.querySelectorAll('.dropdown-menu').forEach(function (m) {
                if (m !== currentMenu) m.classList.add('hidden');
            });
            if (currentMenu) currentMenu.classList.toggle('hidden');
        });
    });

    document.addEventListener('click', function (e) {
        document.querySelectorAll('.dropdown').forEach(function (dropdown) {
            if (!dropdown.contains(e.target)) {
                const menu = dropdown.querySelector('.dropdown-menu');
                if (menu) menu.classList.add('hidden');
            }
        });
        const mobileMenu = document.getElementById('mobile-menu');
        if (mobileMenu && !mobileMenu.classList.contains('hidden') &&
            !mobileMenu.contains(e.target) && (!mobileMenuBtn || !mobileMenuBtn.contains(e.target))) {
            mobileMenu.classList.add('hidden');
        }
    });

    function closeNotification(id) {
        const el = document.getElementById(id);
        if (el) {
            el.style.opacity = '0';
            setTimeout(function () { el.remove(); }, 200);
        }
    }

    setTimeout(function () {
        closeNotification('successMessage');
        closeNotification('errorMessage');
    }, 5000);
</script>
</body>
</html>
