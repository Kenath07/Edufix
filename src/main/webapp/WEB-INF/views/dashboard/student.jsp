<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Student Dashboard - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900">Student Dashboard</h1>
        <p class="text-gray-600">Track your requests and their status</p>
    </div>

    <!-- Stats Overview -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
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
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                    <i class="fas fa-clock text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">In progress</p>
                    <p class="text-2xl font-semibold text-gray-900">${ticketCounts.inProgress}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                    <i class="fas fa-check-circle text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Resolved</p>
                    <p class="text-2xl font-semibold text-gray-900">${ticketCounts.resolved}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-times-circle text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Urgent</p>
                    <p class="text-2xl font-semibold text-gray-900">${ticketCounts.urgent}</p>
                </div>
            </div>
        </div>
    </div>

    <!-- Recent Tickets -->
    <div class="bg-white rounded-lg shadow mb-8">
        <div class="px-6 py-4 border-b border-gray-200 flex justify-between items-center">
            <h2 class="text-xl font-semibold text-gray-800">Your recent tickets</h2>
            <a href="/tickets/create" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                <i class="fas fa-plus mr-2"></i> New Ticket
            </a>
        </div>
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Subject</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Category</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Last Update</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Action</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${recentTickets}" var="ticket">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">${ticket.id}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                            <a href="/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">${ticket.title}</a>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.category}</td>
                        <td class="px-6 py-4 whitespace-nowrap">
                            <c:choose>
                                <c:when test="${ticket.status == 'OPEN'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90]">Open</span>
                                </c:when>
                                <c:when test="${ticket.status == 'IN_PROGRESS'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">In progress</span>
                                </c:when>
                                <c:when test="${ticket.status == 'RESOLVED'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#EAF6EF] text-[#1F5C39] dark:bg-[#16301F] dark:text-[#A8E0BF]">Resolved</span>
                                </c:when>
                                <c:when test="${ticket.status == 'CLOSED'}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#F4EFE6] text-[#57534E] dark:bg-[#2C2721] dark:text-[#D8D0C2]">Closed</span>
                                </c:when>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.updatedAt.toString().replace('T',' ').substring(0,16)}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                            <a href="/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">View</a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty recentTickets}">
                    <tr>
                        <td colspan="6" class="px-6 py-8 text-sm text-gray-500">No tickets yet. Create one and it will appear here.</td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
        <div class="px-6 py-4 bg-gray-50">
            <a href="/tickets" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium">View all tickets</a>
        </div>
    </div>

    <!-- Quick Actions -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center mb-4">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF] mr-4">
                    <i class="fas fa-plus-circle text-xl"></i>
                </div>
                <h3 class="text-lg font-medium text-gray-900">Create a ticket</h3>
            </div>
            <p class="text-gray-600 mb-4">Ask for help with a study or account problem.</p>
            <a href="/tickets/create" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                Create ticket
            </a>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center mb-4">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] mr-4">
                    <i class="fas fa-book text-xl"></i>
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
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF] mr-4">
                    <i class="fas fa-question-circle text-xl"></i>
                </div>
                <h3 class="text-lg font-medium text-gray-900">Get help</h3>
            </div>
            <p class="text-gray-600 mb-4">Read the FAQ or contact the support team.</p>
            <a href="/contact" class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-xl shadow-sm btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-amber-400">
                Get help
            </a>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
