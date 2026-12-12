<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Video health - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900 dark:text-[#F5F1E8]">Video health</h1>
        <p class="text-gray-600 dark:text-[#B7AE9F]">Saved lecture videos checked against YouTube. Dead videos are listed first. The lecturer who owns a video can fix it from its edit page.</p>
    </div>

    <c:if test="${videoHealth.hasIssues}">
        <div class="rounded-xl border border-[#B3261E] bg-[#FBEAE8] dark:bg-[#3A1D1A] px-5 py-4 mb-8 text-[#B3261E] dark:text-[#FF9A90]">
            <p class="text-sm font-medium">
                <i class="fas fa-exclamation-triangle mr-2"></i><c:out value="${videoHealth.issues.size()}"/> dead video${videoHealth.issues.size() == 1 ? '' : 's'} need fixing.
            </p>
        </div>
    </c:if>

    <div class="grid grid-cols-1 sm:grid-cols-3 gap-4 mb-8">
        <div class="bg-white dark:bg-[#1D1A16] rounded-lg shadow p-5">
            <p class="text-xs font-bold uppercase tracking-wide text-[#948C7E]">Checked</p>
            <p class="text-2xl font-bold text-gray-900 dark:text-[#F5F1E8] mt-1"><c:out value="${videoHealth.totalChecked}"/></p>
        </div>
        <div class="bg-white dark:bg-[#1D1A16] rounded-lg shadow p-5">
            <p class="text-xs font-bold uppercase tracking-wide text-[#948C7E]">Live</p>
            <p class="text-2xl font-bold text-[#2E7D32] dark:text-[#9CCC9C] mt-1"><c:out value="${videoHealth.liveCount}"/></p>
        </div>
        <div class="bg-white dark:bg-[#1D1A16] rounded-lg shadow p-5">
            <p class="text-xs font-bold uppercase tracking-wide text-[#948C7E]">Skipped</p>
            <p class="text-2xl font-bold text-gray-900 dark:text-[#F5F1E8] mt-1"><c:out value="${videoHealth.skippedCount}"/></p>
            <p class="text-xs text-gray-500 dark:text-[#948C7E] mt-1">Not YouTube, or YouTube did not answer this time.</p>
        </div>
    </div>

    <div class="bg-white dark:bg-[#1D1A16] rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200 dark:border-[#332E26]">
            <h2 class="text-xl font-semibold text-gray-800 dark:text-[#F5F1E8]">Dead videos</h2>
        </div>
        <c:choose>
            <c:when test="${videoHealth.hasIssues}">
                <div class="overflow-x-auto">
                    <table class="min-w-full divide-y divide-gray-200 dark:divide-[#332E26]">
                        <thead class="bg-gray-50 dark:bg-[#26221C]">
                        <tr>
                            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Lecture</th>
                            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Lecturer</th>
                            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Problem</th>
                            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Saved link</th>
                            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-[#948C7E] uppercase tracking-wider">Fix</th>
                        </tr>
                        </thead>
                        <tbody class="bg-white dark:bg-[#1D1A16] divide-y divide-gray-200 dark:divide-[#332E26]">
                        <c:forEach items="${videoHealth.issues}" var="issue">
                            <tr class="hover:bg-gray-50 dark:hover:bg-[#26221C]">
                                <td class="px-6 py-4 text-sm font-medium text-gray-900 dark:text-[#F5F1E8]">
                                    <a href="${pageContext.request.contextPath}/lectures/${issue.material.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline"><c:out value="${issue.material.title}"/></a>
                                </td>
                                <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500 dark:text-[#B7AE9F]"><c:out value="${issue.material.lecturer.firstName} ${issue.material.lecturer.lastName}"/></td>
                                <td class="px-6 py-4 text-sm text-[#B3261E] dark:text-[#FF9A90]">
                                    <c:out value="${issue.reason}"/>
                                    <c:if test="${not empty issue.videoId}"><span class="block text-xs text-gray-500 dark:text-[#948C7E] mt-1">Video ID: <c:out value="${issue.videoId}"/></span></c:if>
                                </td>
                                <td class="px-6 py-4 text-sm text-gray-500 dark:text-[#B7AE9F] break-all"><c:out value="${issue.material.contentUrl}"/></td>
                                <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                                    <a href="${pageContext.request.contextPath}/lecturer/materials/${issue.material.id}/edit" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">Open edit page</a>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:when>
            <c:otherwise>
                <p class="px-6 py-8 text-sm text-gray-500 dark:text-[#B7AE9F]">
                    <i class="fas fa-check-circle text-[#2E7D32] dark:text-[#9CCC9C] mr-2"></i>No dead videos found. Every checked YouTube lecture video is live.
                </p>
            </c:otherwise>
        </c:choose>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
