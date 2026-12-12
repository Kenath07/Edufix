<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Ticket Details - EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="max-w-4xl mx-auto">
        <nav class="flex mb-6" aria-label="Breadcrumb">
            <ol class="flex items-center space-x-2">
                <li>
                    <a href="${pageContext.request.contextPath}/lecturer/tickets" class="text-gray-400 hover:text-gray-500">Assigned tickets</a>
                </li>
                <li class="flex items-center">
                    <i class="fas fa-chevron-right text-gray-400 mx-2 text-xs"></i>
                    <span class="text-gray-500">Ticket #${ticket.id}</span>
                </li>
            </ol>
        </nav>

        <div class="bg-white rounded-lg shadow overflow-hidden mb-6">
            <div class="px-6 py-5 border-b border-gray-200">
                <h1 class="text-2xl font-bold text-gray-900">${ticket.title}</h1>
                <div class="flex items-center mt-2">
                    <span class="px-2 py-1 text-xs font-medium bg-[#F4EFE6] text-[#57534E] rounded-full mr-2">${ticket.category}</span>
                    <span class="px-2 py-1 text-xs font-medium bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] rounded-full mr-2">${ticket.priority} Priority</span>
                    <span class="px-2 py-1 text-xs font-medium bg-[#F4EFE6] text-[#57534E] dark:bg-[#2C2721] dark:text-[#D8D0C2] rounded-full">${ticket.status}</span>
                </div>
            </div>

            <div class="px-6 py-5">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                    <div>
                        <h3 class="text-sm font-medium text-gray-500">Requested by</h3>
                        <p class="mt-1 text-sm text-gray-900">${ticket.createdBy.firstName} ${ticket.createdBy.lastName}</p>
                    </div>
                    <div>
                        <h3 class="text-sm font-medium text-gray-500">Created</h3>
                        <p class="mt-1 text-sm text-gray-900">${ticket.createdAt.toString().replace('T',' ').substring(0,16)}</p>
                    </div>
                </div>

                <div>
                    <h3 class="text-sm font-medium text-gray-500">Description</h3>
                    <p class="mt-1 text-sm text-gray-900 whitespace-pre-line">${ticket.description}</p>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-lg shadow overflow-hidden mb-6">
            <div class="px-6 py-5 border-b border-gray-200">
                <h2 class="text-lg font-medium text-gray-900">Update status</h2>
            </div>
            <div class="px-6 py-5">
                <form action="${pageContext.request.contextPath}/lecturer/tickets/${ticket.id}/update-status" method="post"
                      class="flex items-end space-x-4">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    <div class="flex-1">
                        <label for="status" class="block text-sm font-medium text-gray-700 mb-1">Status</label>
                        <select id="status" name="status"
                                class="w-full border border-gray-300 rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
                            <c:forEach items="${statuses}" var="s">
                                <option value="${s}" ${s == ticket.status ? 'selected' : ''}>${s}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <button type="submit"
                            class="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta">
                        Update status
                    </button>
                </form>
            </div>
        </div>

        <c:if test="${ticket.status != 'CLOSED'}">
            <div class="bg-white rounded-lg shadow overflow-hidden">
                <div class="px-6 py-5 border-b border-gray-200">
                    <h2 class="text-lg font-medium text-gray-900">Add a reply</h2>
                </div>
                <div class="px-6 py-5">
                    <form action="${pageContext.request.contextPath}/lecturer/tickets/${ticket.id}/add-response" method="post">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                        <div class="mb-4">
                            <label for="response" class="block text-sm font-medium text-gray-700 mb-1">Your reply</label>
                            <textarea id="response" name="response" rows="4" required
                                      class="mt-1 block w-full border border-gray-300 rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-primary focus:border-primary"
                                      placeholder="Write your reply here"></textarea>
                        </div>
                        <div class="flex justify-end">
                            <button type="submit"
                                    class="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta">
                                Send reply
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </c:if>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
