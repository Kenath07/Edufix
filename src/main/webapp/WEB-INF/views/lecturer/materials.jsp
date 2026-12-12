<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="My lecture materials - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8 flex flex-col sm:flex-row sm:items-end sm:justify-between gap-4">
        <div>
            <h1 class="text-3xl font-bold text-gray-900 dark:text-[#F5F1E8]">My lecture materials</h1>
            <p class="text-gray-600 dark:text-[#B7AE9F]">Videos, PDFs, articles and blog posts you share with students</p>
        </div>
        <a href="${pageContext.request.contextPath}/lecturer/materials/new"
           class="btn-gold-cta inline-flex items-center justify-center px-5 py-2.5 text-sm font-semibold whitespace-nowrap shrink-0">
            <i class="fas fa-plus mr-2"></i>New material
        </a>
    </div>

    <c:if test="${not empty videoHealth}">
        <div class="rounded-xl border ${videoHealth.hasIssues ? 'border-[#B3261E] bg-[#FBEAE8] dark:bg-[#3A1D1A]' : 'border-[#2E7D32] bg-[#E8F5E9] dark:bg-[#1B2E1F]'} px-5 py-4 mb-8">
            <h2 class="text-base font-semibold ${videoHealth.hasIssues ? 'text-[#B3261E] dark:text-[#FF9A90]' : 'text-[#2E7D32] dark:text-[#9CCC9C]'}">
                <i class="fas ${videoHealth.hasIssues ? 'fa-exclamation-triangle' : 'fa-check-circle'} mr-2"></i><c:out value="${videoHealth.hasIssues ? 'Video health: dead videos need fixing' : 'Video health: no dead videos'}"/>
            </h2>
            <p class="text-sm mt-1 ${videoHealth.hasIssues ? 'text-[#B3261E] dark:text-[#FF9A90]' : 'text-[#2E7D32] dark:text-[#9CCC9C]'} ">
                Checked <c:out value="${videoHealth.totalChecked}"/> YouTube video${videoHealth.totalChecked == 1 ? '' : 's'} &middot; <c:out value="${videoHealth.liveCount}"/> live &middot; <c:out value="${videoHealth.issues.size()}"/> dead<c:if test="${videoHealth.skippedCount > 0}"> &middot; <c:out value="${videoHealth.skippedCount}"/> skipped (not YouTube or could not check)</c:if>
            </p>
            <c:if test="${videoHealth.hasIssues}">
                <ul class="mt-3 space-y-2">
                    <c:forEach items="${videoHealth.issues}" var="issue">
                        <li class="text-sm flex flex-col sm:flex-row sm:items-center gap-1 sm:gap-3">
                            <span class="font-medium text-gray-900 dark:text-[#F5F1E8]"><c:out value="${issue.material.title}"/></span>
                            <span class="text-gray-600 dark:text-[#B7AE9F]"><c:out value="${issue.reason}"/></span>
                            <c:if test="${not empty issue.videoId}"><span class="text-xs text-gray-500 dark:text-[#948C7E]">Video ID: <c:out value="${issue.videoId}"/></span></c:if>
                            <a href="${pageContext.request.contextPath}/lecturer/materials/${issue.material.id}/edit" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium shrink-0">Fix this video</a>
                        </li>
                    </c:forEach>
                </ul>
            </c:if>
        </div>
    </c:if>

    <div class="bg-white dark:bg-[#1D1A16] rounded-lg shadow mb-8 overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200 dark:border-[#332E26] flex justify-between items-center">
            <h2 class="text-xl font-semibold text-gray-800 dark:text-[#F5F1E8]">Your materials</h2>
            <span class="text-sm text-gray-500 dark:text-[#948C7E]">${materials.size()} item${materials.size() == 1 ? '' : 's'}</span>
        </div>
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200 dark:divide-[#332E26]">
                <thead class="bg-gray-50 dark:bg-[#26221C]">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Title</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Type</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Subject</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Keywords</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Updated</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Actions</th>
                </tr>
                </thead>
                <tbody class="bg-white dark:bg-[#1D1A16] divide-y divide-gray-200 dark:divide-[#332E26]">
                <c:forEach items="${materials}" var="material">
                    <tr class="hover:bg-gray-50 dark:hover:bg-[#26221C]">
                        <td class="px-6 py-4 text-sm font-medium text-gray-900 dark:text-[#F5F1E8]">
                            <a href="${pageContext.request.contextPath}/lectures/${material.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline"><c:out value="${material.title}"/></a>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500 dark:text-[#B7AE9F]">
                            <c:choose>
                                <c:when test="${material.materialType == 'VIDEO'}"><i class="fas fa-play-circle mr-1 text-[#D98A05]"></i>Video</c:when>
                                <c:when test="${material.materialType == 'PDF'}"><i class="fas fa-file-pdf mr-1 text-[#B3261E]"></i>PDF</c:when>
                                <c:when test="${material.materialType == 'BLOG'}"><i class="fas fa-pen mr-1 text-[#2F5BFF]"></i>Blog</c:when>
                                <c:otherwise><i class="fas fa-file-alt mr-1 text-gray-400"></i>Article</c:otherwise>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500 dark:text-[#B7AE9F]"><c:out value="${material.subject}"/></td>
                        <td class="px-6 py-4 text-sm text-gray-500 dark:text-[#B7AE9F]">
                            <c:forEach items="${material.keywordList}" var="kw" varStatus="s">
                                <c:if test="${s.index < 3}"><span class="inline-block px-2 py-0.5 mr-1 mb-1 rounded-full text-[11px] font-medium bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]"><c:out value="${kw}"/></span></c:if>
                            </c:forEach>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500 dark:text-[#B7AE9F]">
                            <c:if test="${not empty material.updatedAt}">${fn:substring(material.updatedAt, 0, 10)}</c:if>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                            <a href="${pageContext.request.contextPath}/lecturer/materials/${material.id}/edit" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline mr-3">Edit</a>
                            <form method="POST" action="${pageContext.request.contextPath}/lecturer/materials/${material.id}/delete" class="inline"
                                  onsubmit="return confirm('Delete this lecture material? Students will no longer see it.');">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                <button type="submit" class="text-[#B3261E] dark:text-[#FF9A90] hover:underline">Delete</button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty materials}">
                    <tr>
                        <td colspan="6" class="px-6 py-8 text-sm text-gray-500 dark:text-[#B7AE9F]">
                            You have not added any lecture materials yet.
                            <a href="${pageContext.request.contextPath}/lecturer/materials/new" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium">Add the first one</a>.
                        </td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <a href="${pageContext.request.contextPath}/lecturer/dashboard" class="inline-flex items-center text-sm font-medium text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">
        <i class="fas fa-arrow-left mr-2"></i>Back to lecturer dashboard
    </a>
</main>

<jsp:include page="../fragments/footer.jsp"/>
