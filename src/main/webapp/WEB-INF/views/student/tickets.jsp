<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="My Tickets - EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="flex flex-col sm:flex-row sm:justify-between sm:items-center gap-4 mb-8">
        <div>
            <h1 class="text-3xl font-bold text-gray-900">My Tickets</h1>
            <p class="text-gray-600">Track your requests and their status</p>
        </div>
        <a href="${pageContext.request.contextPath}/student/tickets/create"
           class="btn-gold-cta font-bold py-3 px-6 rounded-lg transition duration-150 flex items-center">
            <i class="fas fa-plus-circle mr-2"></i> New ticket
        </a>
    </div>

    <div class="bg-white rounded-lg shadow overflow-hidden">
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Subject</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Category</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Priority</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Actions</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${tickets}" var="ticket">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">#${ticket.id}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                            <a href="${pageContext.request.contextPath}/student/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">
                                ${ticket.title}
                            </a>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            <span class="px-2 py-1 text-xs font-medium bg-[#F4EFE6] text-[#57534E] rounded-full">${ticket.category}</span>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap">
                            <c:choose>
                                <c:when test="${ticket.priority == 'HIGH'}">
                                    <span class="px-2 py-1 text-xs font-medium bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90] rounded-full">High</span>
                                </c:when>
                                <c:when test="${ticket.priority == 'MEDIUM'}">
                                    <span class="px-2 py-1 text-xs font-medium bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] rounded-full">Medium</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="px-2 py-1 text-xs font-medium bg-[#EAF6EF] text-[#1F5C39] dark:bg-[#16301F] dark:text-[#A8E0BF] rounded-full">Low</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap">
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
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                            <a href="${pageContext.request.contextPath}/student/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">
                                <i class="fas fa-eye"></i> View
                            </a>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>

        <c:if test="${empty tickets}">
            <div class="text-center py-12">
                <div class="mx-auto h-16 w-16 bg-gray-100 rounded-full flex items-center justify-center mb-4">
                    <i class="fas fa-ticket-alt text-gray-400 text-2xl"></i>
                </div>
                <h3 class="text-lg font-medium text-gray-900 mb-2">No tickets yet</h3>
                <p class="text-gray-500 mb-6">You have no tickets yet.</p>
                <a href="${pageContext.request.contextPath}/student/tickets/create"
                   class="btn-gold-cta font-bold py-2 px-4 rounded-lg transition duration-150">
                    Create your first ticket
                </a>
            </div>
        </c:if>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
