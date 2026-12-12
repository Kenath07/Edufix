<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="fragments/header.jsp">
    <jsp:param name="pageTitle" value="Error - EduFix"/>
</jsp:include>

<jsp:include page="fragments/navigation.jsp"/>

<main class="max-w-2xl mx-auto px-4 py-14 flex-1 text-center">
    <div class="surface-card rounded-2xl shadow-lg p-8 sm:p-10">
        <div class="mx-auto h-20 w-20 bg-red-100 dark:bg-red-950/60 rounded-full flex items-center justify-center mb-6">
            <i class="fas fa-exclamation-triangle text-red-600 dark:text-red-400 text-3xl"></i>
        </div>

        <h1 class="text-3xl font-black text-gray-900 dark:text-white mb-3">
            <c:choose>
                <c:when test="${not empty errorCode}">Error ${errorCode}</c:when>
                <c:otherwise>Something went wrong</c:otherwise>
            </c:choose>
        </h1>

        <p class="text-base text-gray-600 dark:text-slate-300 mb-8">
            <c:choose>
                <c:when test="${not empty errorMessage}">${errorMessage}</c:when>
                <c:otherwise>Try again in a moment.</c:otherwise>
            </c:choose>
        </p>

        <div class="flex flex-wrap justify-center gap-3">
            <a href="${pageContext.request.contextPath}/" class="btn-gold-cta px-6 py-3 rounded-lg text-sm font-semibold inline-flex items-center">
                <i class="fas fa-home mr-2"></i> Home
            </a>
            <a href="${pageContext.request.contextPath}/tickets" class="btn-outline-rose px-6 py-3 rounded-lg text-sm font-semibold inline-flex items-center">
                <i class="fas fa-ticket-alt mr-2"></i> My tickets
            </a>
        </div>
    </div>
</main>

<jsp:include page="fragments/footer.jsp"/>
