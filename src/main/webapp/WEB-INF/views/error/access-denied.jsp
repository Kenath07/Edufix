<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Access denied - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="flex-1 flex items-center justify-center px-4 py-14">
    <div class="max-w-md w-full surface-card rounded-2xl shadow-xl p-8 text-center">
        <div class="mx-auto h-16 w-16 bg-red-100 dark:bg-red-950/60 rounded-full flex items-center justify-center mb-4">
            <i class="fas fa-ban text-red-600 dark:text-red-400 text-2xl"></i>
        </div>
        <h1 class="text-2xl font-black text-gray-900 dark:text-white mb-2">Access denied</h1>
        <p class="text-sm text-gray-600 dark:text-slate-300 mb-6">You cannot open this page with your account.</p>
        <div class="flex justify-center space-x-3">
            <a href="${pageContext.request.contextPath}/dashboard" class="btn-gold-cta px-5 py-2.5 rounded-lg text-sm font-semibold">
                Dashboard
            </a>
            <a href="${pageContext.request.contextPath}/login" class="btn-outline-rose px-5 py-2.5 rounded-lg text-sm font-semibold">
                Sign in
            </a>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
