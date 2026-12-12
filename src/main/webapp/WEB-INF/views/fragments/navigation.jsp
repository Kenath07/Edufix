<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<nav class="edufix-navbar sticky top-0 z-40">
    <div class="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex justify-between items-center h-16">

            <!-- Logo -->
            <a href="${pageContext.request.contextPath}/" class="flex items-center gap-2.5">
                <svg width="26" height="26" viewBox="0 0 26 26" aria-hidden="true">
                    <path d="M3.5 5 H22.5 A2.5 2.5 0 0 1 25 7.5 V10.2 A2.8 2.8 0 0 0 25 15.8 V18.5 A2.5 2.5 0 0 1 22.5 21 H3.5 A2.5 2.5 0 0 1 1 18.5 V15.8 A2.8 2.8 0 0 1 1 10.2 V7.5 A2.5 2.5 0 0 1 3.5 5 Z"
                          fill="#F6A81C"/>
                    <path d="M7.4 13 L10.9 16.4 L18.4 8.6"
                          fill="none" stroke="#1C1B19" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
                </svg>
                <span class="font-display text-lg font-extrabold tracking-tight text-[#1C1B19] dark:text-[#F5F1E8]">EduFix</span>
            </a>

            <!-- Main links -->
            <div class="hidden lg:flex items-center gap-1 text-sm font-medium">
                <a href="${pageContext.request.contextPath}/"
                   class="px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Home</a>
                <a href="${pageContext.request.contextPath}/lectures"
                   class="px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Lectures</a>
                <c:if test="${not empty pageContext.request.userPrincipal}">
                    <a href="${pageContext.request.contextPath}/tickets/create"
                       class="px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">New ticket</a>
                    <a href="${pageContext.request.contextPath}/tickets"
                       class="px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">My tickets</a>
                    <a href="${pageContext.request.contextPath}/dashboard"
                       class="px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Dashboard</a>
                </c:if>
                <a href="${pageContext.request.contextPath}/faq"
                   class="px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Help</a>
            </div>

            <!-- Right controls -->
            <div class="flex items-center gap-2">
                <button type="button" id="theme-toggle" aria-label="Switch between light and dark theme" title="Switch theme"
                        class="theme-toggle-btn h-9 w-9 rounded-md border border-[#E6DFD3] dark:border-[#332E26] text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">
                    <svg class="theme-icon theme-icon-sun" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <circle cx="12" cy="12" r="4"/>
                        <path d="M3 12h1m8-9v1m8 8h1m-9 8v1m-6.4-15.4.7.7m12.1-.7-.7.7m0 11.4.7.7m-12.1-.7-.7.7"/>
                    </svg>
                    <svg class="theme-icon theme-icon-moon" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M12 3c.132 0 .263 0 .393 0a7.5 7.5 0 0 0 7.92 12.446a9 9 0 1 1-8.313-12.454z"/>
                    </svg>
                </button>

                <c:choose>
                    <c:when test="${not empty pageContext.request.userPrincipal}">
                        <div class="hidden md:flex items-center gap-1">
                            <c:if test="${currentUser.role == 'LECTURER'}">
                                <a href="${pageContext.request.contextPath}/lecturer/materials"
                                   class="px-3 py-2 rounded-md text-xs font-semibold text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">My materials</a>
                            </c:if>
                            <c:if test="${currentUser.role == 'SUPPORT_STAFF' || currentUser.role == 'ADMINISTRATIVE_STAFF'}">
                                <a href="${pageContext.request.contextPath}/support/tickets"
                                   class="px-3 py-2 rounded-md text-xs font-semibold text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Support queue</a>
                            </c:if>
                            <c:if test="${currentUser.role == 'ADMINISTRATIVE_STAFF' or currentUser.role == 'SYSTEM_ADMINISTRATOR'}">
                                <a href="${pageContext.request.contextPath}/admin/users"
                                   class="px-3 py-2 rounded-md text-xs font-semibold text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Users</a>
                                <a href="${pageContext.request.contextPath}/admin/video-health"
                                   class="px-3 py-2 rounded-md text-xs font-semibold text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Video health</a>
                            </c:if>
                            <c:if test="${currentUser.role == 'SYSTEM_ADMINISTRATOR'}">
                                <a href="${pageContext.request.contextPath}/system-admin/dashboard"
                                   class="px-3 py-2 rounded-md text-xs font-semibold text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">System admin</a>
                            </c:if>
                            <c:if test="${currentUser.role == 'MANAGEMENT'}">
                                <a href="${pageContext.request.contextPath}/management/analytics"
                                   class="px-3 py-2 rounded-md text-xs font-semibold text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Analytics</a>
                            </c:if>
                        </div>

                        <div class="dropdown relative">
                            <button type="button"
                                    class="flex items-center gap-2 px-2.5 py-1.5 rounded-md border border-[#E6DFD3] dark:border-[#332E26] text-sm font-medium text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">
                                <span class="h-6 w-6 rounded-full bg-[#1C1B19] dark:bg-[#F6A81C] text-white dark:text-[#241A05] flex items-center justify-center text-xs font-bold uppercase">
                                    ${pageContext.request.userPrincipal.name.substring(0, 1)}
                                </span>
                                <span class="hidden sm:inline">${pageContext.request.userPrincipal.name}</span>
                                <i class="fas fa-chevron-down text-[10px] opacity-60"></i>
                            </button>
                            <div class="dropdown-menu hidden absolute right-0 mt-2 w-52 surface-card rounded-lg py-2 z-50">
                                <a href="${pageContext.request.contextPath}/dashboard"
                                   class="block px-4 py-2 text-sm text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">
                                    <i class="fas fa-th-large mr-2 text-[#948C7E]"></i> Dashboard
                                </a>
                                <a href="${pageContext.request.contextPath}/tickets"
                                   class="block px-4 py-2 text-sm text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">
                                    <i class="fas fa-ticket-alt mr-2 text-[#948C7E]"></i> My tickets
                                </a>
                                <a href="${pageContext.request.contextPath}/profile"
                                   class="block px-4 py-2 text-sm text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">
                                    <i class="fas fa-user-circle mr-2 text-[#948C7E]"></i> My profile
                                </a>
                                <a href="${pageContext.request.contextPath}/settings"
                                   class="block px-4 py-2 text-sm text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">
                                    <i class="fas fa-cog mr-2 text-[#948C7E]"></i> Settings
                                </a>
                                <div class="border-t border-[#E6DFD3] dark:border-[#332E26] my-1"></div>
                                <a href="${pageContext.request.contextPath}/logout"
                                   class="block px-4 py-2 text-sm text-[#B3261E] dark:text-[#FF9A90] hover:bg-[#FBEAE8] dark:hover:bg-[#3A1D1A]">
                                    <i class="fas fa-sign-out-alt mr-2"></i> Log out
                                </a>
                            </div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login"
                           class="hidden sm:inline-block px-3 py-2 text-sm font-medium text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C] rounded-md">
                            Sign in
                        </a>
                        <a href="${pageContext.request.contextPath}/register"
                           class="btn-gold-cta px-4 py-2 text-sm font-semibold whitespace-nowrap">
                            Create account
                        </a>
                    </c:otherwise>
                </c:choose>

                <button type="button" id="mobile-menu-button" aria-label="Open menu"
                        class="lg:hidden p-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">
                    <i class="fas fa-bars text-lg"></i>
                </button>
            </div>
        </div>
    </div>

    <!-- Mobile menu -->
    <div class="lg:hidden hidden border-t border-[#E6DFD3] dark:border-[#332E26] bg-white dark:bg-[#1D1A16]" id="mobile-menu">
        <div class="px-4 py-3 space-y-1 text-sm font-medium">
            <a href="${pageContext.request.contextPath}/" class="block px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Home</a>
            <a href="${pageContext.request.contextPath}/lectures" class="block px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Lectures</a>
            <c:if test="${not empty pageContext.request.userPrincipal}">
                <a href="${pageContext.request.contextPath}/tickets/create" class="block px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">New ticket</a>
                <a href="${pageContext.request.contextPath}/tickets" class="block px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">My tickets</a>
                <a href="${pageContext.request.contextPath}/dashboard" class="block px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Dashboard</a>
            </c:if>
            <a href="${pageContext.request.contextPath}/faq" class="block px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Help</a>
            <c:choose>
                <c:when test="${not empty pageContext.request.userPrincipal}">
                    <div class="border-t border-[#E6DFD3] dark:border-[#332E26] my-2"></div>
                    <a href="${pageContext.request.contextPath}/profile" class="block px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">My profile</a>
                    <a href="${pageContext.request.contextPath}/settings" class="block px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]">Settings</a>
                    <a href="${pageContext.request.contextPath}/logout" class="block px-3 py-2 rounded-md text-[#B3261E] dark:text-[#FF9A90]">Log out</a>
                </c:when>
                <c:otherwise>
                    <div class="border-t border-[#E6DFD3] dark:border-[#332E26] my-2"></div>
                    <a href="${pageContext.request.contextPath}/login" class="block px-3 py-2 rounded-md text-[#1C1B19] dark:text-[#F5F1E8]">Sign in</a>
                    <a href="${pageContext.request.contextPath}/register" class="block text-center btn-gold-cta px-4 py-2.5 font-semibold">Create account</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</nav>
