<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="My Profile - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-10 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-black hero-brand-gradient">My Profile</h1>
        <p class="text-sm text-gray-600 dark:text-slate-300 mt-1">Change your name or email address</p>
    </div>

    <div class="surface-card rounded-2xl shadow-sm overflow-hidden">
        <form action="${pageContext.request.contextPath}/profile" method="post" class="p-6 sm:p-8 space-y-5">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <div>
                <label for="username" class="block text-sm font-semibold text-gray-700 dark:text-slate-300 mb-1.5">Username</label>
                <input type="text" id="username" value="${currentUser.username}" disabled
                       class="w-full px-3.5 py-2.5 rounded-xl border border-gray-300 dark:border-slate-700 bg-gray-100 dark:bg-slate-800 text-gray-500 text-sm"/>
            </div>
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                    <label for="firstName" class="block text-sm font-semibold text-gray-700 dark:text-slate-300 mb-1.5">First Name *</label>
                    <input type="text" id="firstName" name="firstName" required maxlength="50"
                           value="${currentUser.firstName}"
                           class="w-full px-3.5 py-2.5 rounded-xl border border-gray-300 dark:border-slate-700 text-sm focus:outline-none focus:ring-2 focus:ring-amber-400"/>
                </div>
                <div>
                    <label for="lastName" class="block text-sm font-semibold text-gray-700 dark:text-slate-300 mb-1.5">Last Name *</label>
                    <input type="text" id="lastName" name="lastName" required maxlength="50"
                           value="${currentUser.lastName}"
                           class="w-full px-3.5 py-2.5 rounded-xl border border-gray-300 dark:border-slate-700 text-sm focus:outline-none focus:ring-2 focus:ring-amber-400"/>
                </div>
            </div>
            <div>
                <label for="email" class="block text-sm font-semibold text-gray-700 dark:text-slate-300 mb-1.5">Email *</label>
                <input type="email" id="email" name="email" required
                       value="${currentUser.email}"
                       class="w-full px-3.5 py-2.5 rounded-xl border border-gray-300 dark:border-slate-700 text-sm focus:outline-none focus:ring-2 focus:ring-amber-400"/>
            </div>
            <div class="pt-2 flex justify-end">
                <button type="submit" class="btn-gold-cta px-6 py-2.5 rounded-lg text-sm font-semibold">
                    Save changes
                </button>
            </div>
        </form>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
