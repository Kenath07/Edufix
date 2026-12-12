<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="fragments/header.jsp">
    <jsp:param name="pageTitle" value="EduFix Support Desk"/>
</jsp:include>

<jsp:include page="fragments/navigation.jsp"/>

<main class="flex-1">
    <!-- Hero -->
    <section class="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 pt-10 pb-14 lg:pt-16 lg:pb-20">
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-10 lg:gap-14 items-center min-w-0">

            <!-- Illustration -->
            <div class="relative order-2 lg:order-1 flex items-center justify-center min-w-0 px-2">
                <svg viewBox="0 0 520 440" class="w-full max-w-[460px] min-w-0" role="img" aria-label="A student waving next to a book and a planet">
                    <!-- soft paper blob -->
                    <path d="M96 118 C150 44 300 30 386 92 C470 152 470 286 392 350 C314 414 168 414 104 342 C40 270 42 192 96 118 Z"
                          fill="#F4EFE6"/>
                    <!-- blue dots grid -->
                    <g fill="#2F5BFF">
                        <circle cx="72" cy="96" r="4"/><circle cx="90" cy="96" r="4"/><circle cx="108" cy="96" r="4"/>
                        <circle cx="72" cy="114" r="4"/><circle cx="90" cy="114" r="4"/><circle cx="108" cy="114" r="4"/>
                    </g>
                    <!-- orange starburst -->
                    <path d="M392 58 L402 86 L430 96 L402 106 L392 134 L382 106 L354 96 L382 86 Z" fill="#F26522"/>
                    <path d="M120 320 L128 342 L150 350 L128 358 L120 380 L112 358 L90 350 L112 342 Z" fill="#F26522"/>
                    <!-- planet -->
                    <circle cx="430" cy="196" r="30" fill="#F6A81C"/>
                    <ellipse cx="430" cy="196" rx="52" ry="12" fill="none" stroke="#1C1B19" stroke-width="3" transform="rotate(-18 430 196)"/>
                    <!-- small blue sparkles -->
                    <path d="M330 300 L334 312 L346 316 L334 320 L330 332 L326 320 L314 316 L326 312 Z" fill="#2F5BFF"/>
                    <path d="M196 74 L199 83 L208 86 L199 89 L196 98 L193 89 L184 86 L193 83 Z" fill="#2F5BFF"/>
                    <!-- mascot circle -->
                    <circle cx="262" cy="238" r="118" fill="#FFFFFF" stroke="#1C1B19" stroke-width="2"/>
                    <clipPath id="mascotClip">
                        <circle cx="262" cy="238" r="112"/>
                    </clipPath>
                    <image href="${pageContext.request.contextPath}/images/mascot-boy.png"
                           x="150" y="126" width="224" height="224"
                           preserveAspectRatio="xMidYMid slice" clip-path="url(#mascotClip)"/>
                    <!-- book base -->
                    <path d="M150 356 C190 344 228 352 262 366 C296 352 334 344 374 356 L366 386 C330 376 296 384 262 396 C228 384 194 376 158 386 Z"
                          fill="#FFFFFF" stroke="#1C1B19" stroke-width="2.5" stroke-linejoin="round"/>
                    <path d="M262 366 L262 396" stroke="#1C1B19" stroke-width="2"/>
                </svg>
            </div>

            <!-- Copy -->
            <div class="order-1 lg:order-2">
                <p class="eyebrow mb-4">University support desk</p>

                <h1 class="font-display text-4xl sm:text-5xl xl:text-[2.9rem] font-extrabold leading-[1.12] text-[#1C1B19] dark:text-[#F5F1E8]">
                    Report a problem.<br>
                    <span class="hero-highlight">Track the answer.</span>
                </h1>

                <p class="mt-5 text-base sm:text-lg text-[#6B6459] dark:text-[#B7AE9F] leading-relaxed max-w-lg">
                    Open a ticket for an academic, exam, registration, IT or payment problem. The right team gets it, and you follow every reply in one place.
                </p>

                <div class="mt-7 flex flex-wrap items-center gap-3">
                    <c:choose>
                        <c:when test="${empty pageContext.request.userPrincipal}">
                            <a href="${pageContext.request.contextPath}/register"
                               class="btn-gold-cta inline-flex items-center px-6 py-3 text-sm font-semibold">
                                Create a free account
                                <span class="ml-2">&rarr;</span>
                            </a>
                            <a href="${pageContext.request.contextPath}/login"
                               class="btn-outline-rose inline-flex items-center px-6 py-3 text-sm font-semibold">
                                Sign in
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/tickets/create"
                               class="btn-gold-cta inline-flex items-center px-6 py-3 text-sm font-semibold">
                                Create a ticket
                                <span class="ml-2">&rarr;</span>
                            </a>
                            <a href="${pageContext.request.contextPath}/dashboard"
                               class="btn-outline-rose inline-flex items-center px-6 py-3 text-sm font-semibold">
                                Open my dashboard
                            </a>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="mt-8 flex flex-wrap items-center gap-x-6 gap-y-2 text-sm text-[#6B6459] dark:text-[#B7AE9F]">
                    <span class="inline-flex items-center gap-2"><i class="fas fa-user-graduate text-[#D98A05]"></i> For all university students</span>
                    <span class="inline-flex items-center gap-2"><i class="fas fa-clock text-[#D98A05]"></i> Replies from lecturers and support staff</span>
                </div>
            </div>
        </div>
    </section>

    <!-- What you get -->
    <section id="features" class="border-t border-[#E6DFD3] dark:border-[#332E26] bg-white dark:bg-[#1A1713]">
        <div class="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 py-14">
            <div class="max-w-xl mb-10">
                <p class="eyebrow mb-3">What you get</p>
                <h2 class="font-display text-2xl sm:text-3xl font-extrabold text-[#1C1B19] dark:text-[#F5F1E8]">
                    From problem to answer in four steps
                </h2>
            </div>

            <c:set var="askHref" value="${pageContext.request.contextPath}/tickets/create"/>
            <c:set var="trackHref" value="${pageContext.request.contextPath}/tickets"/>
            <c:set var="dashHref" value="${pageContext.request.contextPath}/dashboard"/>
            <c:if test="${empty pageContext.request.userPrincipal}">
                <c:set var="askHref" value="${pageContext.request.contextPath}/register"/>
                <c:set var="trackHref" value="${pageContext.request.contextPath}/login"/>
                <c:set var="dashHref" value="${pageContext.request.contextPath}/login"/>
            </c:if>

            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-5">
                <a href="${askHref}"
                   class="surface-card rounded-xl p-6 hover:-translate-y-0.5 transition-transform">
                    <div class="h-10 w-10 rounded-lg bg-[#FDF0D5] text-[#8A5A00] flex items-center justify-center text-lg mb-4">
                        <i class="fas fa-file-alt"></i>
                    </div>
                    <h3 class="font-display text-base font-bold text-[#1C1B19] dark:text-[#F5F1E8] mb-2">Create a ticket</h3>
                    <p class="text-sm text-[#6B6459] dark:text-[#B7AE9F] leading-relaxed">
                        Send your problem to the right team with a subject, category and priority.
                    </p>
                </a>

                <a href="${trackHref}"
                   class="surface-card rounded-xl p-6 hover:-translate-y-0.5 transition-transform">
                    <div class="h-10 w-10 rounded-lg bg-[#E9EDFF] text-[#2F5BFF] flex items-center justify-center text-lg mb-4">
                        <i class="fas fa-book-open"></i>
                    </div>
                    <h3 class="font-display text-base font-bold text-[#1C1B19] dark:text-[#F5F1E8] mb-2">Track your tickets</h3>
                    <p class="text-sm text-[#6B6459] dark:text-[#B7AE9F] leading-relaxed">
                        See the status of every request: open, in progress or resolved.
                    </p>
                </a>

                <a href="${dashHref}"
                   class="surface-card rounded-xl p-6 hover:-translate-y-0.5 transition-transform">
                    <div class="h-10 w-10 rounded-lg bg-[#FDF0D5] text-[#8A5A00] flex items-center justify-center text-lg mb-4">
                        <i class="fas fa-th-large"></i>
                    </div>
                    <h3 class="font-display text-base font-bold text-[#1C1B19] dark:text-[#F5F1E8] mb-2">Your dashboard</h3>
                    <p class="text-sm text-[#6B6459] dark:text-[#B7AE9F] leading-relaxed">
                        See your open tickets and the latest replies in one place.
                    </p>
                </a>

                <a href="${pageContext.request.contextPath}/faq"
                   class="surface-card rounded-xl p-6 hover:-translate-y-0.5 transition-transform">
                    <div class="h-10 w-10 rounded-lg bg-[#E9EDFF] text-[#2F5BFF] flex items-center justify-center text-lg mb-4">
                        <i class="fas fa-comments"></i>
                    </div>
                    <h3 class="font-display text-base font-bold text-[#1C1B19] dark:text-[#F5F1E8] mb-2">Help centre</h3>
                    <p class="text-sm text-[#6B6459] dark:text-[#B7AE9F] leading-relaxed">
                        Read common questions, or contact the support team.
                    </p>
                </a>
            </div>
        </div>
    </section>
</main>

<jsp:include page="fragments/ai-chat.jsp"/>

<jsp:include page="fragments/footer.jsp"/>
