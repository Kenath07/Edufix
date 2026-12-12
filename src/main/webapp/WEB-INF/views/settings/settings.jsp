<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Settings - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-10 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-black hero-brand-gradient">Settings</h1>
        <p class="text-sm text-gray-600 dark:text-slate-300 mt-1">Your account details and password</p>
    </div>

    <div class="surface-card rounded-2xl shadow-sm overflow-hidden mb-6">
        <div class="px-6 py-5 border-b border-gray-200/70 dark:border-slate-700/70">
            <h2 class="text-lg font-bold text-gray-900 dark:text-white flex items-center">
                <i class="fas fa-user-circle mr-2 text-amber-500"></i> Account
            </h2>
        </div>
        <div class="px-6 py-5 text-sm text-gray-700 dark:text-slate-200 space-y-3">
            <p class="flex justify-between"><span class="font-semibold text-gray-600 dark:text-slate-400">Username</span><span>${currentUser.username}</span></p>
            <p class="flex justify-between"><span class="font-semibold text-gray-600 dark:text-slate-400">Name</span><span>${currentUser.firstName} ${currentUser.lastName}</span></p>
            <p class="flex justify-between"><span class="font-semibold text-gray-600 dark:text-slate-400">Email</span><span>${currentUser.email}</span></p>
            <p class="flex justify-between items-center">
                <span class="font-semibold text-gray-600 dark:text-slate-400">Email status</span>
                <c:choose>
                    <c:when test="${currentUser.emailVerificationStatus == 'VERIFIED'}">
                        <span class="px-2.5 py-0.5 text-xs font-bold bg-emerald-100 text-emerald-800 dark:bg-emerald-950/60 dark:text-emerald-300 rounded-full">Verified</span>
                    </c:when>
                    <c:otherwise>
                        <span class="px-2.5 py-0.5 text-xs font-bold bg-amber-100 text-amber-800 dark:bg-amber-950/60 dark:text-amber-300 rounded-full">Not verified</span>
                    </c:otherwise>
                </c:choose>
            </p>
            <div class="pt-2">
                <a href="${pageContext.request.contextPath}/profile" class="btn-outline-rose inline-flex items-center px-4 py-2 rounded-lg text-sm font-semibold">
                    <i class="fas fa-edit mr-2"></i> Edit profile
                </a>
            </div>
        </div>
    </div>

    <c:if test="${currentUser.role == 'ADMINISTRATIVE_STAFF' or currentUser.role == 'SYSTEM_ADMINISTRATOR'}">
    <div class="surface-card rounded-2xl shadow-sm overflow-hidden mb-6">
        <div class="px-6 py-5 border-b border-gray-200/70 dark:border-slate-700/70">
            <h2 class="text-lg font-bold text-gray-900 dark:text-white flex items-center">
                <i class="fas fa-robot mr-2 text-amber-500"></i> AI helper (Fixy) — API key
            </h2>
        </div>
        <div class="p-6 space-y-5">
            <c:if test="${not empty apiKeyError}">
                <div class="px-4 py-3 rounded-lg text-sm font-semibold bg-red-50 text-red-800 dark:bg-red-950/50 dark:text-red-200 border border-red-200 dark:border-red-900/70">
                    ${apiKeyError}
                </div>
            </c:if>
            <c:if test="${not empty message}">
                <div class="px-4 py-3 rounded-lg text-sm font-semibold bg-emerald-50 text-emerald-800 dark:bg-emerald-950/50 dark:text-emerald-200 border border-emerald-200 dark:border-emerald-900/70">
                    ${message}
                </div>
            </c:if>
            <div>
                <p class="text-sm font-semibold text-gray-600 dark:text-slate-400 mb-2">Current API key</p>
                <div class="flex items-center gap-2">
                    <c:choose>
                        <c:when test="${aiApiKeySet}">
                            <code id="aiApiKeyValue" class="flex-1 min-w-0 px-3 py-2.5 rounded-lg bg-gray-50 dark:bg-slate-800 border border-gray-200 dark:border-slate-700 text-sm text-gray-900 dark:text-slate-100 break-all">${aiApiKeyMasked}</code>
                            <button type="button" id="aiApiKeyToggle" class="btn-outline-rose inline-flex items-center px-4 py-2 rounded-lg text-sm font-semibold shrink-0">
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
            <form action="${pageContext.request.contextPath}/settings/api-key" method="post" class="space-y-4">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <div>
                    <label for="apiKey" class="block text-sm font-semibold text-gray-700 dark:text-slate-200 mb-1.5">New API key</label>
                    <input type="password" id="apiKey" name="apiKey" autocomplete="off" spellcheck="false"
                           class="w-full px-3 py-2.5 rounded-lg border border-gray-300 dark:border-slate-600 bg-white dark:bg-slate-800 text-sm text-gray-900 dark:text-slate-100 focus:outline-none focus:ring-2 focus:ring-amber-400"
                           placeholder="Paste the new API key here"/>
                </div>
                <label class="flex items-center gap-2 text-sm text-gray-600 dark:text-slate-300">
                    <input type="checkbox" id="apiKeyVisible" class="rounded border-gray-300 dark:border-slate-600"/>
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
    </c:if>

    <div class="surface-card rounded-2xl shadow-sm overflow-hidden">
        <div class="px-6 py-5 border-b border-gray-200/70 dark:border-slate-700/70">
            <h2 class="text-lg font-bold text-gray-900 dark:text-white flex items-center">
                <i class="fas fa-key mr-2 text-amber-500"></i> Change password
            </h2>
        </div>
        <form action="${pageContext.request.contextPath}/settings/password" method="post" class="p-6 space-y-5">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <div>
                <label for="currentPassword">Current password *</label>
                <input type="password" id="currentPassword" name="currentPassword" required
                       placeholder="Enter your current password"/>
            </div>
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                    <label for="newPassword">New password *</label>
                    <input type="password" id="newPassword" name="newPassword" required minlength="6"
                           placeholder="At least 6 characters"/>
                </div>
                <div>
                    <label for="confirmPassword">Confirm new password *</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" required minlength="6"
                           placeholder="Enter it again"/>
                </div>
            </div>
            <div class="pt-2 flex justify-end">
                <button type="submit" class="btn-gold-cta px-6 py-2.5 rounded-lg text-sm font-semibold">
                    <i class="fas fa-save mr-2"></i> Change password
                </button>
            </div>
        </form>
    </div>
</main>

<script>
(function () {
    var toggle = document.getElementById('aiApiKeyToggle');
    var value = document.getElementById('aiApiKeyValue');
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
    var visible = document.getElementById('apiKeyVisible');
    var input = document.getElementById('apiKey');
    if (visible && input) {
        visible.addEventListener('change', function () {
            input.type = visible.checked ? 'text' : 'password';
        });
    }
})();
</script>
<jsp:include page="../fragments/footer.jsp"/>