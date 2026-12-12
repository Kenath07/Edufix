<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Reports - EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900">Reports</h1>
        <p class="text-gray-600">How many tickets we get and how fast we close them</p>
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

    <div class="bg-white rounded-lg shadow overflow-hidden mb-8">
        <div class="px-6 py-4 border-b border-gray-200">
            <h2 class="text-xl font-semibold text-gray-800">Tickets by month</h2>
        </div>
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Month</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Tickets</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${ticketTrends}" var="row">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">${row.month}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">${row.tickets}</td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
        <c:if test="${empty ticketTrends}">
            <div class="text-center py-8 text-gray-500">No data yet.</div>
        </c:if>
    </div>

    <div class="bg-white rounded-lg shadow overflow-hidden mb-8">
        <div class="px-6 py-4 border-b border-gray-200">
            <h2 class="text-xl font-semibold text-gray-800">Tickets by category</h2>
        </div>
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Category</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Tickets</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${categoryTrends}" var="row">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">${row.category}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">${row.tickets}</td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
        <c:if test="${empty categoryTrends}">
            <div class="text-center py-8 text-gray-500">No data yet.</div>
        </c:if>
    </div>

    <div class="bg-white rounded-lg shadow overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200">
            <h2 class="text-xl font-semibold text-gray-800">Resolution time by month</h2>
        </div>
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Month</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Average resolution (minutes)</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${resolutionTrends}" var="row">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">${row.month}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">${row.avgResolutionMinutes}</td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
        <c:if test="${empty resolutionTrends}">
            <div class="text-center py-8 text-gray-500">No data yet.</div>
        </c:if>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
