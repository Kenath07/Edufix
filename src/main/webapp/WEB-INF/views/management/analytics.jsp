<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Analytics - EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900">Analytics</h1>
        <p class="text-gray-600">Where tickets come from and how the team is doing</p>
    </div>

    <!-- Charts -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-8 mb-8">
        <div class="bg-white rounded-lg shadow p-6">
            <h2 class="text-lg font-medium text-gray-900 mb-4">Tickets by status</h2>
            <canvas id="statusChart" style="max-height:260px;"></canvas>
        </div>
        <div class="bg-white rounded-lg shadow p-6">
            <h2 class="text-lg font-medium text-gray-900 mb-4">Tickets by category</h2>
            <canvas id="categoryChart" style="max-height:260px;"></canvas>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
    <script>
        var statusLabels = [<c:forEach items="${statusStats}" var="entry">"${entry.key}",</c:forEach>];
        var statusValues = [<c:forEach items="${statusStats}" var="entry">${entry.value},</c:forEach>];
        var categoryLabels = [<c:forEach items="${categoryStats}" var="entry">"${entry.key}",</c:forEach>];
        var categoryValues = [<c:forEach items="${categoryStats}" var="entry">${entry.value},</c:forEach>];

        new Chart(document.getElementById('statusChart'), {
            type: 'doughnut',
            data: {
                labels: statusLabels,
                datasets: [{
                    data: statusValues,
                    backgroundColor: ['#F26522', '#F6A81C', '#2E7D4F', '#948C7E']
                }]
            },
            options: { responsive: true }
        });

        new Chart(document.getElementById('categoryChart'), {
            type: 'bar',
            data: {
                labels: categoryLabels,
                datasets: [{
                    label: 'Tickets',
                    data: categoryValues,
                    backgroundColor: '#2F5BFF'
                }]
            },
            options: { responsive: true, scales: { y: { beginAtZero: true, ticks: { precision: 0 } } } }
        });
    </script>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-8 mb-8">
        <div class="bg-white rounded-lg shadow p-6">
            <h2 class="text-lg font-medium text-gray-900 mb-4">Category breakdown</h2>
            <c:choose>
                <c:when test="${empty categoryStats}">
                    <p class="text-gray-500">No data yet.</p>
                </c:when>
                <c:otherwise>
                    <div class="space-y-4">
                        <c:forEach items="${categoryStats}" var="entry">
                            <div class="flex justify-between items-center p-3 bg-gray-50 rounded">
                                <span class="text-sm font-medium text-gray-700">${entry.key}</span>
                                <span class="text-lg font-bold text-gray-900">${entry.value}</span>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <h2 class="text-lg font-medium text-gray-900 mb-4">Resolution time</h2>
            <div class="flex items-center">
                <div class="p-3 rounded-full bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] mr-4">
                    <i class="fas fa-clock text-xl"></i>
                </div>
                <div>
                    <p class="text-sm font-medium text-gray-600">Average resolution time (minutes)</p>
                    <p class="text-2xl font-semibold text-gray-900">${resolutionStats}</p>
                </div>
            </div>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
        <div class="bg-white rounded-lg shadow p-6">
            <h2 class="text-lg font-medium text-gray-900 mb-4">Tickets by month</h2>
            <c:choose>
                <c:when test="${empty monthlyStats}">
                    <p class="text-gray-500">No data yet.</p>
                </c:when>
                <c:otherwise>
                    <div class="space-y-4">
                        <c:forEach items="${monthlyStats}" var="entry">
                            <div class="flex justify-between items-center p-3 bg-gray-50 rounded">
                                <span class="text-sm font-medium text-gray-700">${entry.key}</span>
                                <span class="text-lg font-bold text-gray-900">${entry.value}</span>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <div class="bg-white rounded-lg shadow p-6">
            <h2 class="text-lg font-medium text-gray-900 mb-4">Staff performance</h2>
            <c:choose>
                <c:when test="${empty supportPerformance}">
                    <p class="text-gray-500">No data yet.</p>
                </c:when>
                <c:otherwise>
                    <div class="space-y-4">
                        <c:forEach items="${supportPerformance}" var="entry">
                            <div class="flex justify-between items-center p-3 bg-gray-50 rounded">
                                <span class="text-sm font-medium text-gray-700">${entry.key}</span>
                                <span class="text-lg font-bold text-gray-900">${entry.value}</span>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
