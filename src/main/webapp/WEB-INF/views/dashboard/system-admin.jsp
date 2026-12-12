<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="System Admin Dashboard - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900">System Administrator Dashboard</h1>
        <p class="text-gray-600">See every ticket and user account</p>
    </div>

    <c:if test="${not empty message}">
        <div class="mb-6 bg-emerald-50 dark:bg-emerald-950/50 border-l-4 border-emerald-500 p-4 rounded">
            <p class="text-sm text-emerald-700 dark:text-emerald-300">${message}</p>
        </div>
    </c:if>

    <!-- Stats Overview -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-slate-100 text-slate-700 dark:bg-slate-800 dark:text-slate-200">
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
                    <i class="fas fa-folder-open text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Open and in progress</p>
                    <p class="text-2xl font-semibold text-gray-900">${ticketCounts.open + ticketCounts.inProgress}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-users text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Total users</p>
                    <p class="text-2xl font-semibold text-gray-900">${userCounts.total}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                    <i class="fas fa-user-check text-xl"></i>
                </div>
                <div class="ml-4">
                    <p class="text-sm font-medium text-gray-600">Active users</p>
                    <p class="text-2xl font-semibold text-gray-900">${userCounts.active}</p>
                </div>
            </div>
        </div>
    </div>

    <!-- Users Management Table -->
    <div class="bg-white rounded-lg shadow mb-8">
        <div class="px-6 py-4 border-b border-gray-200 flex justify-between items-center">
            <h2 class="text-xl font-semibold text-gray-800">System users</h2>
            <span class="text-sm text-gray-500">${users.size()} accounts</span>
        </div>
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">User</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Email</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Role</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Action</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${users}" var="u">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">${u.id}</td>
                        <td class="px-6 py-4 whitespace-nowrap">
                            <div class="text-sm font-medium text-gray-900">${u.firstName} ${u.lastName}</div>
                            <div class="text-xs text-gray-500">@${u.username}</div>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${u.email}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-700">
                            <form action="/system-admin/users/${u.id}/update-role" method="post" class="flex items-center space-x-2">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                <select name="role" class="border border-gray-300 rounded px-2 py-1 text-xs">
                                    <c:forEach items="${roles}" var="r">
                                        <option value="${r}" <c:if test="${u.role == r}">selected</c:if>>${r}</option>
                                    </c:forEach>
                                </select>
                                <button type="submit" class="text-xs btn-gold-cta px-2 py-1 rounded">
                                    Save
                                </button>
                            </form>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap">
                            <c:choose>
                                <c:when test="${u.enabled}">
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#EAF6EF] text-[#1F5C39] dark:bg-[#16301F] dark:text-[#A8E0BF]">Active</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90]">Disabled</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm">
                            <form action="/system-admin/users/${u.id}/toggle-status" method="post">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                <button type="submit" class="text-xs px-3 py-1 rounded border border-gray-300 hover:bg-gray-100">
                                    ${u.enabled ? 'Disable' : 'Enable'}
                                </button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <!-- All Tickets Table -->
    <div class="bg-white rounded-lg shadow">
        <div class="px-6 py-4 border-b border-gray-200 flex justify-between items-center">
            <h2 class="text-xl font-semibold text-gray-800">All tickets</h2>
            <a href="/tickets" class="text-sm text-[#2F5BFF] dark:text-[#7C97FF] hover:underline font-medium">Open the ticket list</a>
        </div>
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Title</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Category</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Priority</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Created by</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Assigned To</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${allTickets}" var="ticket" end="9">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">${ticket.id}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                            <a href="/tickets/${ticket.id}" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">${ticket.title}</a>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.category}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.priority}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.status}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${ticket.createdBy.username}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            ${ticket.assignedTo != null ? ticket.assignedTo.username : 'Unassigned'}
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
