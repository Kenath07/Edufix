<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Support Dashboard - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900">Support Staff Dashboard</h1>
        <p class="text-gray-600">Answer and close student tickets</p>
    </div>

    <!-- Stats Overview -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-ticket-alt text-xl"></i>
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
                    <p class="text-sm font-medium text-gray-600">Average reply time</p>
                    <p class="text-2xl font-semibold text-gray-900">${avgResponseTime}h</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                    <i class="fas fa-check-circle text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Resolved today</p>
                    <p class="text-2xl font-semibold text-gray-900">${resolvedToday}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-exclamation-circle text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">High priority</p>
                    <p class="text-2xl font-semibold text-gray-900">${highPriorityCount}</p>
                </div>
            </div>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-8 mb-8">
        <!-- Assigned tickets -->
        <div class="bg-white rounded-lg shadow">
            <div class="px-6 py-4 border-b border-gray-200">
                <h2 class="text-xl font-semibold text-gray-800">Your assigned tickets</h2>
            </div>
            <div class="overflow-x-auto">
                <table class="min-w-full divide-y divide-gray-200">
                    <thead class="bg-gray-50">
                    <tr>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Subject</th>
                        <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Priority</th>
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
                            <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                                <a href="/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">Respond</a>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty assignedTickets}">
                        <tr>
                            <td colspan="4" class="px-6 py-8 text-sm text-gray-500">Nothing is assigned to you yet.</td>
                        </tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
            <div class="px-6 py-4 bg-gray-50">
                <a href="/tickets" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium">View all assigned tickets</a>
            </div>
        </div>

        <!-- Unassigned tickets -->
        <div class="bg-white rounded-lg shadow">
            <div class="px-6 py-4 border-b border-gray-200">
                <h2 class="text-xl font-semibold text-gray-800">Unassigned tickets</h2>
            </div>
            <div class="overflow-x-auto">
                <table class="min-w-full divide-y divide-gray-200">
                    <thead class="bg-gray-50">
                    <tr>
                        <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                        <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Subject</th>
                        <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Category</th>
                        <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Action</th>
                    </tr>
                    </thead>
                    <tbody class="bg-white divide-y divide-gray-200">
                    <c:forEach items="${unassignedTickets}" var="ticket" end="4">
                        <tr class="hover:bg-gray-50">
                            <td class="px-4 py-4 whitespace-nowrap text-sm font-medium text-gray-900">${ticket.id}</td>
                            <td class="px-4 py-4 text-sm text-gray-900">
                                <a href="/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">${ticket.title}</a>
                            </td>
                            <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.category}</td>
                            <td class="px-4 py-4 whitespace-nowrap text-sm font-medium">
                                <form action="/support/tickets/${ticket.id}/assign" method="post" class="inline">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    <button type="submit" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium">Assign to me</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty unassignedTickets}">
                        <tr>
                            <td colspan="4" class="px-6 py-8 text-sm text-gray-500">The queue is empty.</td>
                        </tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
            <div class="px-6 py-4 bg-gray-50">
                <a href="/tickets" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium">View all unassigned tickets</a>
            </div>
        </div>
    </div>

    <!-- Quick Actions -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center mb-4">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF] mr-4">
                    <i class="fas fa-list text-xl"></i>
                </div>
                <h3 class="text-lg font-medium text-gray-900">Ticket queue</h3>
            </div>
            <p class="text-gray-600 mb-4">See unassigned tickets and take one.</p>
            <a href="/support/tickets" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                Open queue
            </a>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center mb-4">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] mr-4">
                    <i class="fas fa-database text-xl"></i>
                </div>
                <h3 class="text-lg font-medium text-gray-900">Help centre</h3>
            </div>
            <p class="text-gray-600 mb-4">Read answers to common questions.</p>
            <a href="/faq" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                Open help centre
            </a>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center mb-4">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] mr-4">
                    <i class="fas fa-chart-bar text-xl"></i>
                </div>
                <h3 class="text-lg font-medium text-gray-900">Your numbers</h3>
            </div>
            <p class="text-gray-600 mb-4">See your reply times and resolution numbers.</p>
            <a href="/support/tickets" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-500">
                View numbers
            </a>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
