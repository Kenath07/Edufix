<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="All tickets - EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900">All tickets</h1>
        <p class="text-gray-600">Open any ticket to assign it or change its status</p>
    </div>

    <div class="bg-white rounded-lg shadow overflow-hidden">
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Subject</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Requested by</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Assigned to</th>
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
                            <a href="${pageContext.request.contextPath}/admin/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">${ticket.title}</a>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            ${ticket.createdBy.firstName} ${ticket.createdBy.lastName}
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            <c:choose>
                                <c:when test="${not empty ticket.assignedTo}">
                                    ${ticket.assignedTo.firstName} ${ticket.assignedTo.lastName}
                                </c:when>
                                <c:otherwise><span class="text-gray-400">Unassigned</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.priority}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.status}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                            <a href="${pageContext.request.contextPath}/admin/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">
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
                <p class="text-gray-500">No one has created a ticket yet.</p>
            </div>
        </c:if>

        <c:if test="${totalTickets > 0}">
            <div class="px-4 py-3 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 border-t border-gray-200 sm:px-6">
                <p class="text-sm text-gray-700">
                    Showing <span class="font-medium">${firstResult}</span> to
                    <span class="font-medium">${lastResult}</span> of
                    <span class="font-medium">${totalTickets}</span> tickets
                </p>
                <div class="flex items-center gap-2">
                    <c:choose>
                        <c:when test="${page > 0}">
                            <a href="${pageContext.request.contextPath}/admin/tickets?page=${page - 1}"
                               class="px-3 py-1.5 text-sm font-medium rounded-md border border-gray-300 hover:bg-gray-50">Previous</a>
                        </c:when>
                        <c:otherwise>
                            <span class="px-3 py-1.5 text-sm font-medium rounded-md border border-gray-200 text-gray-400 cursor-not-allowed">Previous</span>
                        </c:otherwise>
                    </c:choose>
                    <span class="text-sm text-gray-500">Page ${page + 1} of ${totalPages}</span>
                    <c:choose>
                        <c:when test="${page + 1 < totalPages}">
                            <a href="${pageContext.request.contextPath}/admin/tickets?page=${page + 1}"
                               class="px-3 py-1.5 text-sm font-medium rounded-md border border-gray-300 hover:bg-gray-50">Next</a>
                        </c:when>
                        <c:otherwise>
                            <span class="px-3 py-1.5 text-sm font-medium rounded-md border border-gray-200 text-gray-400 cursor-not-allowed">Next</span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </c:if>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
