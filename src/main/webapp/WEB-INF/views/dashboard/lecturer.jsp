<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Lecturer Dashboard - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900">Lecturer Dashboard</h1>
        <p class="text-gray-600">Answer the tickets assigned to you</p>
    </div>

    <!-- Stats Overview -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-tasks text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Assigned tickets</p>
                    <p class="text-2xl font-semibold text-gray-900">${assignedTickets.size()}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                    <i class="fas fa-clock text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Waiting for a reply</p>
                    <p class="text-2xl font-semibold text-gray-900">${pendingTicketsCount}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                    <i class="fas fa-check-circle text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Resolved this week</p>
                    <p class="text-2xl font-semibold text-gray-900">${resolvedThisWeek}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-chart-line text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Average reply time</p>
                    <p class="text-2xl font-semibold text-gray-900">${avgResponseTime}h</p>
                </div>
            </div>
        </div>
    </div>

    <!-- Assigned tickets -->
    <div class="bg-white rounded-lg shadow mb-8">
        <div class="px-6 py-4 border-b border-gray-200 flex justify-between items-center">
            <h2 class="text-xl font-semibold text-gray-800">Your assigned tickets</h2>
            <a href="/tickets" class="text-sm text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium">View all</a>
        </div>
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Subject</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Student</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Priority</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Action</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${assignedTickets}" var="ticket" end="4">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">${ticket.id}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                            <a href="/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">${ticket.title}</a>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.createdBy.firstName} ${ticket.createdBy.lastName}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            <c:choose>
                                <c:when test="${ticket.priority == 'HIGH'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90]">High</span>
                                </c:when>
                                <c:when test="${ticket.priority == 'MEDIUM'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">Medium</span>
                                </c:when>
                                <c:when test="${ticket.priority == 'LOW'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#EAF6EF] text-[#1F5C39] dark:bg-[#16301F] dark:text-[#A8E0BF]">Low</span>
                                </c:when>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap">
                            <c:choose>
                                <c:when test="${ticket.status == 'OPEN'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90]">Open</span>
                                </c:when>
                                <c:when test="${ticket.status == 'IN_PROGRESS'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">In Progress</span>
                                </c:when>
                                <c:when test="${ticket.status == 'RESOLVED'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#EAF6EF] text-[#1F5C39] dark:bg-[#16301F] dark:text-[#A8E0BF]">Resolved</span>
                                </c:when>
                                <c:when test="${ticket.status == 'CLOSED'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#F4EFE6] text-[#57534E] dark:bg-[#2C2721] dark:text-[#D8D0C2]">Closed</span>
                                </c:when>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                            <a href="/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">Respond</a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty assignedTickets}">
                    <tr>
                        <td colspan="6" class="px-6 py-8 text-sm text-gray-500">Nothing is assigned to you yet.</td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Next deadlines -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">Next deadlines</h3>
            <ul class="divide-y divide-gray-200">
                <c:forEach items="${upcomingDeadlines}" var="deadline" end="3">
                    <li class="py-3">
                        <div class="flex space-x-3">
                            <div class="flex-shrink-0">
                                <i class="fas fa-calendar-day text-rose-600 dark:text-rose-300"></i>
                            </div>
                            <div class="min-w-0 flex-1">
                                <p class="text-sm font-medium text-gray-900">${deadline.title}</p>
                                <p class="text-sm text-gray-500">Status: ${deadline.status} • Priority: ${deadline.priority}</p>
                            </div>
                        </div>
                    </li>
                </c:forEach>
            </ul>
            <a href="/lecturer/tickets" class="mt-4 block text-sm text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium">View all tickets</a>
            <a href="/lecturer/materials" class="mt-2 block text-sm text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium">Manage lecture materials</a>
        </div>

        <!-- Quick Actions -->
        <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-medium text-gray-900 mb-4">Quick Actions</h3>
            <div class="grid grid-cols-1 gap-3">
                <a href="/lecturer/tickets?status=open" class="inline-flex items-center justify-between p-3 border border-gray-200 rounded-lg hover:bg-gray-50">
                    <div class="flex items-center">
                        <div class="p-2 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF] mr-3">
                            <i class="fas fa-exclamation-circle"></i>
                        </div>
                        <span class="text-sm font-medium text-gray-900">Urgent Tickets</span>
                    </div>
                    <i class="fas fa-chevron-right text-gray-400"></i>
                </a>
                <a href="/lecturer/materials" class="inline-flex items-center justify-between p-3 border border-gray-200 rounded-lg hover:bg-gray-50">
                    <div class="flex items-center">
                        <div class="p-2 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF] mr-3">
                            <i class="fas fa-book"></i>
                        </div>
                        <span class="text-sm font-medium text-gray-900">My lecture materials</span>
                    </div>
                    <i class="fas fa-chevron-right text-gray-400"></i>
                </a>
                <a href="/lecturer/tickets" class="inline-flex items-center justify-between p-3 border border-gray-200 rounded-lg hover:bg-gray-50">
                    <div class="flex items-center">
                        <div class="p-2 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] mr-3">
                            <i class="fas fa-bullhorn"></i>
                        </div>
                        <span class="text-sm font-medium text-gray-900">Open ticket queue</span>
                    </div>
                    <i class="fas fa-chevron-right text-gray-400"></i>
                </a>
            </div>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
