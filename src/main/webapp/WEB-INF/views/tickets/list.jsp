<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="My Tickets - EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="flex flex-col sm:flex-row sm:justify-between sm:items-center gap-4 mb-8">
        <div>
            <h1 class="text-3xl font-bold text-gray-900">My Tickets</h1>
            <p class="text-gray-600">Track your requests and their status</p>
            <c:if test="${not empty searchQuery}">
                <p class="text-sm text-gray-500 mt-1">
                    Results for "${searchQuery}" — <a class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline" href="${pageContext.request.contextPath}/tickets">clear search</a>
                </p>
            </c:if>
        </div>
        <a href="${pageContext.request.contextPath}/tickets/create"
           class="btn-gold-cta font-bold py-3 px-6 rounded-lg transition duration-150 flex items-center whitespace-nowrap shrink-0 self-start sm:self-auto">
            <i class="fas fa-plus-circle mr-2"></i> New ticket
        </a>
    </div>

    <!-- Filter and Search -->
    <form action="${pageContext.request.contextPath}/tickets" method="get"
          class="bg-white rounded-lg shadow p-5 mb-6">
        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
            <div class="lg:col-span-2">
                <label for="ticketSearch" class="block text-sm font-medium text-gray-700 mb-2">Search</label>
                <div class="relative">
                    <input type="text" id="ticketSearch" name="q" value="${searchQuery}"
                           placeholder="Subject, description or ticket number"
                           class="w-full border border-gray-300 rounded-xl px-3 py-2 pl-10 focus:outline-none focus:ring-2 focus:ring-primary">
                    <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                        <i class="fas fa-search text-gray-400"></i>
                    </div>
                </div>
            </div>
            <div>
                <label for="statusFilter" class="block text-sm font-medium text-gray-700 mb-2">Status</label>
                <select id="statusFilter" name="status"
                        class="w-full border border-gray-300 rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
                    <option value="">All statuses</option>
                    <c:forEach items="${statuses}" var="s">
                        <option value="${s}" ${s == statusFilter ? 'selected' : ''}>${s.label}</option>
                    </c:forEach>
                </select>
            </div>
            <div>
                <label for="categoryFilter" class="block text-sm font-medium text-gray-700 mb-2">Category</label>
                <select id="categoryFilter" name="category"
                        class="w-full border border-gray-300 rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
                    <option value="">All categories</option>
                    <c:forEach items="${categories}" var="c">
                        <option value="${c}" ${c == categoryFilter ? 'selected' : ''}>${c.label}</option>
                    </c:forEach>
                </select>
            </div>
            <div>
                <label for="priorityFilter" class="block text-sm font-medium text-gray-700 mb-2">Priority</label>
                <select id="priorityFilter" name="priority"
                        class="w-full border border-gray-300 rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
                    <option value="">All priorities</option>
                    <c:forEach items="${priorities}" var="p">
                        <option value="${p}" ${p == priorityFilter ? 'selected' : ''}>${p.label}</option>
                    </c:forEach>
                </select>
            </div>
            <div>
                <label for="fromDate" class="block text-sm font-medium text-gray-700 mb-2">Created from</label>
                <input type="date" id="fromDate" name="from" value="${fromDate}"
                       class="w-full border border-gray-300 rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
            </div>
            <div>
                <label for="toDate" class="block text-sm font-medium text-gray-700 mb-2">Created to</label>
                <input type="date" id="toDate" name="to" value="${toDate}"
                       class="w-full border border-gray-300 rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
            </div>
        </div>
        <div class="mt-4 flex flex-wrap items-center gap-3">
            <button type="submit"
                    class="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta">
                <i class="fas fa-filter mr-2"></i> Apply filters
            </button>
            <c:if test="${hasFilters}">
                <a href="${pageContext.request.contextPath}/tickets"
                   class="text-sm font-medium text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">Clear all</a>
            </c:if>
            <span class="ml-auto text-sm text-gray-500">
                ${totalTickets} ticket<c:if test="${totalTickets != 1}">s</c:if> found
            </span>
        </div>
    </form>

    <!-- Tickets Table -->
    <div class="bg-white rounded-lg shadow overflow-hidden">
        <c:if test="${not empty tickets}">
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Subject</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Category</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Priority</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Created</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Actions</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${tickets}" var="ticket">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">#${ticket.id}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                            <a href="${pageContext.request.contextPath}/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">
                                    ${ticket.subject}
                            </a>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            <span class="px-2 py-1 text-xs font-medium bg-[#F4EFE6] text-[#57534E] rounded-full">${ticket.category}</span>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            <c:choose>
                                <c:when test="${ticket.priority == 'HIGH'}">
                                    <span class="px-2 py-1 text-xs font-medium bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90] rounded-full">High</span>
                                </c:when>
                                <c:when test="${ticket.priority == 'MEDIUM'}">
                                    <span class="px-2 py-1 text-xs font-medium bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] rounded-full">Medium</span>
                                </c:when>
                                <c:when test="${ticket.priority == 'LOW'}">
                                    <span class="px-2 py-1 text-xs font-medium bg-[#EAF6EF] text-[#1F5C39] dark:bg-[#16301F] dark:text-[#A8E0BF] rounded-full">Low</span>
                                </c:when>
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
                                <c:when test="${ticket.status == 'CLOSED'}">
                                    <span class="px-2 py-1 text-xs font-medium bg-[#F4EFE6] text-[#57534E] dark:bg-[#2C2721] dark:text-[#D8D0C2] rounded-full">Closed</span>
                                </c:when>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            ${ticket.createdAt.toString().replace('T',' ').substring(0,16)}
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                            <a href="${pageContext.request.contextPath}/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline mr-3">
                                <i class="fas fa-eye"></i> View
                            </a>
                            <c:if test="${ticket.status != 'CLOSED'}">
                                <a href="${pageContext.request.contextPath}/tickets/${ticket.id}/edit" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">
                                    <i class="fas fa-edit"></i> Edit
                                </a>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
        </c:if>

        <!-- Empty State -->
        <c:if test="${empty tickets}">
            <div class="text-center py-12">
                <div class="mx-auto h-16 w-16 bg-gray-100 rounded-full flex items-center justify-center mb-4">
                    <i class="fas fa-ticket-alt text-gray-400 text-2xl"></i>
                </div>
                <c:choose>
                    <c:when test="${hasFilters}">
                        <h3 class="text-lg font-medium text-gray-900 mb-2">No tickets match these filters</h3>
                        <p class="text-gray-500 mb-6">Change the filters or clear them to see all your tickets.</p>
                        <a href="${pageContext.request.contextPath}/tickets"
                           class="btn-gold-cta font-bold py-2 px-4 rounded-lg transition duration-150">
                            Clear filters
                        </a>
                    </c:when>
                    <c:otherwise>
                        <h3 class="text-lg font-medium text-gray-900 mb-2">No tickets yet</h3>
                        <p class="text-gray-500 mb-6">You have no tickets yet.</p>
                        <a href="${pageContext.request.contextPath}/tickets/create"
                           class="btn-gold-cta font-bold py-2 px-4 rounded-lg transition duration-150">
                            Create your first ticket
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>
        </c:if>

        <!-- Pagination -->
        <c:if test="${totalTickets > 0}">
            <div class="bg-white px-4 py-3 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 border-t border-gray-200 sm:px-6">
                <p class="text-sm text-gray-700">
                    Showing <span class="font-medium">${firstResult}</span> to
                    <span class="font-medium">${lastResult}</span> of
                    <span class="font-medium">${totalTickets}</span> tickets
                </p>
                <div class="flex items-center gap-2">
                    <c:url var="prevUrl" value="/tickets">
                        <c:param name="q" value="${searchQuery}"/>
                        <c:param name="status" value="${statusFilter}"/>
                        <c:param name="category" value="${categoryFilter}"/>
                        <c:param name="priority" value="${priorityFilter}"/>
                        <c:param name="from" value="${fromDate}"/>
                        <c:param name="to" value="${toDate}"/>
                        <c:param name="page" value="${page - 1}"/>
                    </c:url>
                    <c:url var="nextUrl" value="/tickets">
                        <c:param name="q" value="${searchQuery}"/>
                        <c:param name="status" value="${statusFilter}"/>
                        <c:param name="category" value="${categoryFilter}"/>
                        <c:param name="priority" value="${priorityFilter}"/>
                        <c:param name="from" value="${fromDate}"/>
                        <c:param name="to" value="${toDate}"/>
                        <c:param name="page" value="${page + 1}"/>
                    </c:url>
                    <c:choose>
                        <c:when test="${page > 0}">
                            <a href="${prevUrl}"
                               class="px-3 py-1.5 text-sm font-medium rounded-md border border-gray-300 hover:bg-gray-50">Previous</a>
                        </c:when>
                        <c:otherwise>
                            <span class="px-3 py-1.5 text-sm font-medium rounded-md border border-gray-200 text-gray-400 cursor-not-allowed">Previous</span>
                        </c:otherwise>
                    </c:choose>
                    <span class="text-sm text-gray-500">Page ${page + 1} of ${totalPages}</span>
                    <c:choose>
                        <c:when test="${page + 1 < totalPages}">
                            <a href="${nextUrl}"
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