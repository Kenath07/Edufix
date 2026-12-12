<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Management Dashboard - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900">Management Dashboard</h1>
        <p class="text-gray-600">Ticket numbers and team performance</p>
    </div>

    <!-- Report download by date range -->
    <form action="${pageContext.request.contextPath}/management/reports/pdf" method="get"
          class="bg-white rounded-lg shadow p-6 mb-8">
        <h2 class="text-lg font-semibold text-gray-900 mb-1">Download PDF report</h2>
        <p class="text-sm text-gray-600 mb-4">Choose one month or any period. The report holds only the tickets created in that period.</p>
        <div class="grid grid-cols-1 sm:grid-cols-3 gap-4 sm:items-end">
            <div>
                <label for="reportFrom" class="block text-sm font-medium text-gray-700 mb-2">From date</label>
                <input type="date" id="reportFrom" name="from" value="${reportFrom}" required
                       class="w-full border border-gray-300 rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
            </div>
            <div>
                <label for="reportTo" class="block text-sm font-medium text-gray-700 mb-2">To date</label>
                <input type="date" id="reportTo" name="to" value="${reportTo}" required
                       class="w-full border border-gray-300 rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
            </div>
            <div>
                <button type="submit"
                        class="w-full inline-flex items-center justify-center gap-2 px-5 py-2.5 text-sm font-semibold rounded-xl btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                    <i class="fas fa-file-pdf" aria-hidden="true"></i>
                    Download PDF
                </button>
            </div>
        </div>
    </form>

    <!-- Stats Overview -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                    <i class="fas fa-ticket-alt text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Total tickets</p>
                    <p class="text-2xl font-semibold text-gray-900">${ticketCounts.total}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-clock text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Average resolution time</p>
                    <p class="text-2xl font-semibold text-gray-900">${resolutionStats.avgHours}h</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                    <i class="fas fa-user-check text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Resolution rate</p>
                    <p class="text-2xl font-semibold text-gray-900">${satisfactionRate}%</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-users text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Active staff</p>
                    <p class="text-2xl font-semibold text-gray-900">${activeStaffCount}</p>
                </div>
            </div>
            <p class="mt-2 text-xs text-gray-500">
                Working on ${activeTicketsCount} tickets now
            </p>
        </div>
    </div>

    <!-- Charts and Analytics -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-8 mb-8">
        <!-- Ticket Status Chart -->
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">Tickets by status</h3>
            <div class="space-y-4">
                <div class="flex justify-between items-center p-3 bg-red-50 rounded">
                    <span class="text-sm font-medium text-rose-800 dark:text-rose-300">Open</span>
                    <span class="text-lg font-bold text-rose-900 dark:text-rose-200">${ticketCounts.open}</span>
                </div>
                <div class="flex justify-between items-center p-3 bg-yellow-50 rounded">
                    <span class="text-sm font-medium text-amber-800 dark:text-amber-300">In Progress</span>
                    <span class="text-lg font-bold text-amber-900 dark:text-amber-200">${ticketCounts.inProgress}</span>
                </div>
                <div class="flex justify-between items-center p-3 bg-green-50 rounded">
                    <span class="text-sm font-medium text-emerald-800 dark:text-emerald-300">Resolved</span>
                    <span class="text-lg font-bold text-emerald-900 dark:text-emerald-200">${ticketCounts.resolved}</span>
                </div>
                <div class="flex justify-between items-center p-3 bg-gray-100 rounded">
                    <span class="text-sm font-medium text-gray-800">Closed</span>
                    <span class="text-lg font-bold text-gray-900">${ticketCounts.closed}</span>
                </div>
            </div>
        </div>

        <!-- Category Distribution -->
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">Tickets by category</h3>
            <div class="space-y-4">
                <c:forEach items="${categoryStats}" var="category">
                    <div>
                        <div class="flex justify-between mb-1">
                            <span class="text-sm font-medium text-gray-700">${category.key}</span>
                            <span class="text-sm font-medium text-gray-700">${categoryCounts[category.key]} (${category.value}%)</span>
                        </div>
                        <div class="w-full bg-gray-200 rounded-full h-2">
                            <div class="bg-amber-500 h-2 rounded-full" style="width: ${category.value}%"></div>
                        </div>
                    </div>
                </c:forEach>
                <c:if test="${empty categoryStats}">
                    <p class="text-sm text-gray-500">No tickets yet, so there is nothing to show here.</p>
                </c:if>
            </div>
        </div>
    </div>

    <!-- Staff performance -->
    <div class="bg-white rounded-lg shadow mb-8">
        <div class="px-6 py-4 border-b border-gray-200">
            <h2 class="text-xl font-semibold text-gray-800">Staff performance</h2>
        </div>
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Staff Member</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Assigned tickets</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Resolved</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Average time</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Satisfaction</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${supportPerformance}" var="staff">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap">
                            <div class="flex items-center">
                                <div class="flex-shrink-0 h-10 w-10">
                                    <div class="h-10 w-10 rounded-full bg-amber-100 dark:bg-amber-950/40 flex items-center justify-center">
                                        <span class="font-medium text-amber-700 dark:text-amber-300">${not empty staff.firstName ? staff.firstName.substring(0, 1) : ''}${not empty staff.lastName ? staff.lastName.substring(0, 1) : ''}</span>
                                    </div>
                                </div>
                                <div class="ml-4">
                                    <div class="text-sm font-medium text-gray-900">${staff.firstName} ${staff.lastName}</div>
                                    <div class="text-sm text-gray-500">
                                        <c:choose>
                                            <c:when test="${staff.role == 'ADMINISTRATIVE_STAFF'}">Administrative staff</c:when>
                                            <c:when test="${staff.role == 'SUPPORT_STAFF'}">Support staff</c:when>
                                            <c:when test="${staff.role == 'LECTURER'}">Lecturer</c:when>
                                            <c:when test="${staff.role == 'SYSTEM_ADMINISTRATOR'}">System administrator</c:when>
                                            <c:when test="${staff.role == 'MANAGEMENT'}">Management</c:when>
                                            <c:otherwise>Student</c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">${staff.assignedTickets}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">${staff.resolvedTickets}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">${staff.avgResolutionTime}h</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                            <div class="flex items-center">
                                <div class="w-16 bg-gray-200 rounded-full h-2 mr-2">
                                    <div class="bg-amber-500 h-2 rounded-full" style="width: ${staff.satisfactionRate}%"></div>
                                </div>
                                <span>${staff.satisfactionRate}%</span>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Quick Reports -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">Full report</h3>
            <p class="text-gray-600 mb-4">Download the full report as a PDF file</p>
            <a href="${pageContext.request.contextPath}/management/reports/pdf?from=${reportFrom}&to=${reportTo}" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                Download PDF
            </a>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">Staff review</h3>
            <p class="text-gray-600 mb-4">See how each staff member is doing</p>
            <a href="/management/reports" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                Open review
            </a>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">System settings</h3>
            <p class="text-gray-600 mb-4">Change system settings</p>
            <a href="/settings" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                System settings
            </a>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
