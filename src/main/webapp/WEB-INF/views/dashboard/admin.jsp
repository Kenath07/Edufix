<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Admin Dashboard - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900">Admin Dashboard</h1>
        <p class="text-gray-600">Tickets, users and open work at a glance</p>
    </div>

    <!-- Stats Overview -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-ticket-alt text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Total tickets</p>
                    <p class="text-2xl font-semibold text-gray-900">${ticketCounts.total}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-exclamation-circle text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Open tickets</p>
                    <p class="text-2xl font-semibold text-gray-900">${ticketCounts.open}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-users text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Total users</p>
                    <p class="text-2xl font-semibold text-gray-900">${userCount}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                    <i class="fas fa-check-circle text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Resolved tickets</p>
                    <p class="text-2xl font-semibold text-gray-900">${ticketCounts.resolved}</p>
                </div>
            </div>
        </div>
    </div>

    <!-- Recent Tickets -->
    <div class="bg-white rounded-lg shadow mb-8">
        <div class="px-6 py-4 border-b border-gray-200">
            <h2 class="text-xl font-semibold text-gray-800">Recent Tickets</h2>
        </div>
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Subject</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Category</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Created</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${recentTickets}" var="ticket">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">${ticket.id}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                            <a href="/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">${ticket.title}</a>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.category}</td>
                        <td class="px-6 py-4 whitespace-nowrap">
                            <c:choose>
                                <c:when test="${ticket.status == 'OPEN'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90]">Open</span>
                                </c:when>
                                <c:when test="${ticket.status == 'IN_PROGRESS'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">In Progress</span>
                                </c:when>
                                <c:when test="${ticket.status == 'RESOLVED'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#EAF6EF] text-[#1F5C39] dark:bg-[#16301F] dark:text-[#A8E0BF]">Resolved</span>
                                </c:when>
                                <c:when test="${ticket.status == 'CLOSED'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#F4EFE6] text-[#57534E] dark:bg-[#2C2721] dark:text-[#D8D0C2]">Closed</span>
                                </c:when>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.createdAt.toString().replace('T',' ').substring(0,16)}</td>
                    </tr>
                </c:forEach>
                <c:if test="${empty recentTickets}">
                    <tr>
                        <td colspan="5" class="px-6 py-8 text-sm text-gray-500">No tickets yet. New requests will appear here.</td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
        <div class="px-6 py-4 bg-gray-50">
            <a href="/tickets" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium">View all tickets</a>
        </div>
    </div>

    <!-- AI API key (admin only) -->
    <div class="surface-card rounded-lg shadow mb-8">
        <div class="px-6 py-4 border-b border-gray-200 dark:border-slate-700/70 flex items-center justify-between gap-4">
            <h2 class="text-xl font-semibold text-gray-800 dark:text-slate-100 flex items-center">
                <i class="fas fa-robot mr-2 text-amber-500"></i> AI Helper Settings
            </h2>
            <c:choose>
                <c:when test="${aiApiKeySet}">
                    <span class="px-2.5 py-0.5 text-xs font-bold bg-emerald-100 text-emerald-800 dark:bg-emerald-950/60 dark:text-emerald-300 rounded-full">Key active</span>
                </c:when>
                <c:otherwise>
                    <span class="px-2.5 py-0.5 text-xs font-bold bg-red-100 text-red-800 dark:bg-red-950/60 dark:text-red-300 rounded-full">No key</span>
                </c:otherwise>
            </c:choose>
        </div>
        <div class="p-6 space-y-5">
            <c:if test="${not empty apiKeyError}">
                <div class="px-4 py-3 rounded-lg text-sm font-semibold bg-red-50 text-red-800 dark:bg-red-950/50 dark:text-red-200 border border-red-200 dark:border-red-900/70">${apiKeyError}</div>
            </c:if>
            <c:if test="${not empty message}">
                <div class="px-4 py-3 rounded-lg text-sm font-semibold bg-emerald-50 text-emerald-800 dark:bg-emerald-950/50 dark:text-emerald-200 border border-emerald-200 dark:border-emerald-900/70">${message}</div>
            </c:if>
            <div>
                <p class="text-sm font-semibold text-gray-600 dark:text-slate-400 mb-2">Current API key</p>
                <div class="flex items-center gap-2">
                    <c:choose>
                        <c:when test="${aiApiKeySet}">
                            <code id="adminApiKeyValue" class="flex-1 min-w-0 px-3 py-2.5 rounded-lg bg-gray-50 dark:bg-slate-800 border border-gray-200 dark:border-slate-700 text-sm text-gray-900 dark:text-slate-100 break-all">${aiApiKeyMasked}</code>
                            <button type="button" id="adminApiKeyToggle" class="btn-outline-rose inline-flex items-center px-4 py-2 rounded-lg text-sm font-semibold shrink-0">
                                <i class="fas fa-eye mr-2"></i> Show
                            </button>
                        </c:when>
                        <c:otherwise>
                            <span class="flex-1 px-3 py-2.5 rounded-lg bg-gray-50 dark:bg-slate-800 border border-gray-200 dark:border-slate-700 text-sm text-gray-500">No API key saved yet</span>
                        </c:otherwise>
                    </c:choose>
                </div>
                <p class="text-xs text-gray-500 dark:text-slate-400 mt-2">
                    <c:choose>
                        <c:when test="${aiApiKeySaved}">This key is saved in the database.</c:when>
                        <c:otherwise>This key comes from the settings file. Save a new key here and the app will use it.</c:otherwise>
                    </c:choose>
                </p>
            </div>
            <form action="${pageContext.request.contextPath}/admin/settings/api-key" method="post" class="space-y-4">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <div>
                    <label for="adminApiKey" class="block text-sm font-semibold text-gray-700 dark:text-slate-200 mb-1.5">New API key</label>
                    <input type="password" id="adminApiKey" name="apiKey" autocomplete="off" spellcheck="false"
                           class="w-full px-3 py-2.5 rounded-lg border border-gray-300 dark:border-slate-600 bg-white dark:bg-slate-800 text-sm text-gray-900 dark:text-slate-100 focus:outline-none focus:ring-2 focus:ring-amber-400"
                           placeholder="Paste the new API key here"/>
                </div>
                <label class="flex items-center gap-2 text-sm text-gray-600 dark:text-slate-300">
                    <input type="checkbox" id="adminApiKeyVisible" class="rounded border-gray-300 dark:border-slate-600"/>
                    Show the key while I type
                </label>
                <div class="flex justify-end">
                    <button type="submit" class="btn-gold-cta px-6 py-2.5 rounded-lg text-sm font-semibold">
                        <i class="fas fa-save mr-2"></i> Replace API key
                    </button>
                </div>
                <p class="text-xs text-gray-500 dark:text-slate-400">The new key applies at once. Fixy uses it for the next answer. You do not need to edit code or restart the app.</p>
            </form>
        </div>
    </div>

    <script>
    (function () {
        var toggle = document.getElementById('adminApiKeyToggle');
        var value = document.getElementById('adminApiKeyValue');
        var masked = value ? value.textContent : '';
        var realKey = null;
        var shown = false;
        if (toggle && value) {
            toggle.addEventListener('click', function () {
                if (!shown && realKey === null) {
                    toggle.disabled = true;
                    toggle.innerHTML = '<i class="fas fa-spinner fa-spin mr-2"></i> Checking...';
                    fetch('${pageContext.request.contextPath}/admin/settings/api-key/reveal', {
                        method: 'POST',
                        headers: { 'X-CSRF-TOKEN': '${_csrf.token}' },
                        credentials: 'same-origin'
                    }).then(function (response) {
                        return response.json();
                    }).then(function (data) {
                        realKey = data && data.apiKey ? data.apiKey : '';
                        if (!realKey) {
                            throw new Error('No key');
                        }
                        value.textContent = realKey;
                        shown = true;
                        toggle.innerHTML = '<i class="fas fa-eye-slash mr-2"></i> Hide';
                    }).catch(function () {
                        value.textContent = masked;
                        toggle.innerHTML = '<i class="fas fa-eye mr-2"></i> Show';
                    }).then(function () {
                        toggle.disabled = false;
                    });
                } else {
                    shown = !shown;
                    value.textContent = shown ? realKey : masked;
                    toggle.innerHTML = shown
                        ? '<i class="fas fa-eye-slash mr-2"></i> Hide'
                        : '<i class="fas fa-eye mr-2"></i> Show';
                }
            });
        }
        var visible = document.getElementById('adminApiKeyVisible');
        var input = document.getElementById('adminApiKey');
        if (visible && input) {
            visible.addEventListener('change', function () {
                input.type = visible.checked ? 'text' : 'password';
            });
        }
    })();
    </script>

    <!-- Quick Actions -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">User Management</h3>
            <p class="text-gray-600 mb-4">Manage system users and permissions</p>
            <a href="/admin/users" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                Manage Users
            </a>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">Video Health</h3>
            <p class="text-gray-600 mb-4">Find saved lecture videos that are deleted or private on YouTube</p>
            <a href="/admin/video-health" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                Check videos
            </a>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">System Reports</h3>
            <p class="text-gray-600 mb-4">Generate and view system reports</p>
            <a href="/admin/tickets" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                View Reports
            </a>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">Ticket Assignment</h3>
            <p class="text-gray-600 mb-4">Assign unassigned tickets to staff</p>
            <a href="/admin/tickets?filter=unassigned" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                Assign Tickets
            </a>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
