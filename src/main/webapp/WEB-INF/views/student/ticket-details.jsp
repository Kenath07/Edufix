<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Ticket Details - EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="max-w-4xl mx-auto">
        <nav class="flex mb-6" aria-label="Breadcrumb">
            <ol class="flex items-center space-x-2">
                <li>
                    <a href="${pageContext.request.contextPath}/student/tickets" class="text-gray-400 hover:text-gray-500">My tickets</a>
                </li>
                <li class="flex items-center">
                    <i class="fas fa-chevron-right text-gray-400 mx-2 text-xs"></i>
                    <span class="text-gray-500">Ticket #${ticket.id}</span>
                </li>
            </ol>
        </nav>

        <div class="bg-white rounded-lg shadow overflow-hidden">
            <div class="px-6 py-5 border-b border-gray-200 flex justify-between items-start">
                <div>
                    <h1 class="text-2xl font-bold text-gray-900">${ticket.title}</h1>
                    <div class="flex items-center mt-2">
                        <span class="px-2 py-1 text-xs font-medium bg-[#F4EFE6] text-[#57534E] rounded-full mr-2">${ticket.category}</span>
                        <c:choose>
                            <c:when test="${ticket.status == 'OPEN'}">
                                <span class="px-2 py-1 text-xs font-medium bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90] rounded-full">Open</span>
                            </c:when>
                            <c:when test="${ticket.status == 'IN_PROGRESS'}">
                                <span class="px-2 py-1 text-xs font-medium bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] rounded-full">In Progress</span>
                            </c:when>
                            <c:when test="${ticket.status == 'RESOLVED'}">
                                <span class="px-2 py-1 text-xs font-medium bg-[#EAF6EF] text-[#1F5C39] dark:bg-[#16301F] dark:text-[#A8E0BF] rounded-full">Resolved</span>
                            </c:when>
                            <c:otherwise>
                                <span class="px-2 py-1 text-xs font-medium bg-[#F4EFE6] text-[#57534E] dark:bg-[#2C2721] dark:text-[#D8D0C2] rounded-full">Closed</span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
                <c:if test="${ticket.status != 'CLOSED'}">
                    <form action="${pageContext.request.contextPath}/student/tickets/${ticket.id}/close" method="post">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                        <button type="submit"
                                class="inline-flex items-center px-3 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-xl text-gray-700 bg-white hover:bg-gray-50">
                            <i class="fas fa-lock mr-2"></i> Close ticket
                        </button>
                    </form>
                </c:if>
            </div>

            <div class="px-6 py-5">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                    <div>
                        <h3 class="text-sm font-medium text-gray-500">Priority</h3>
                        <p class="mt-1 text-sm text-gray-900">${ticket.priority}</p>
                    </div>
                    <div>
                        <h3 class="text-sm font-medium text-gray-500">Created</h3>
                        <p class="mt-1 text-sm text-gray-900">${ticket.createdAt.toString().replace('T',' ').substring(0,16)}</p>
                    </div>
                    <div>
                        <h3 class="text-sm font-medium text-gray-500">Last updated</h3>
                        <p class="mt-1 text-sm text-gray-900">${ticket.updatedAt.toString().replace('T',' ').substring(0,16)}</p>
                    </div>
                    <c:if test="${not empty ticket.assignedTo}">
                        <div>
                            <h3 class="text-sm font-medium text-gray-500">Assigned to</h3>
                            <p class="mt-1 text-sm text-gray-900">${ticket.assignedTo.firstName} ${ticket.assignedTo.lastName}</p>
                        </div>
                    </c:if>
                </div>

                <div>
                    <h3 class="text-sm font-medium text-gray-500">Description</h3>
                    <p class="mt-1 text-sm text-gray-900 whitespace-pre-line">${ticket.description}</p>
                </div>

                <c:if test="${not empty ticket.attachments}">
                    <div class="mt-6">
                        <h3 class="text-sm font-medium text-gray-500">Attachments</h3>
                        <ul class="mt-1 border border-gray-200 rounded-xl divide-y divide-gray-200">
                            <c:forEach items="${ticket.attachments}" var="attachment">
                                <li class="pl-3 pr-4 py-3 flex items-center text-sm">
                                    <i class="fas fa-paperclip text-gray-400 mr-2"></i>
                                    <span class="truncate">${attachment.fileName}</span>
                                </li>
                            </c:forEach>
                        </ul>
                    </div>
                </c:if>
            </div>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
