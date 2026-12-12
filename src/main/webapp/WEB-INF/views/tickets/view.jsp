<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="${ticket.subject} - EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="max-w-4xl mx-auto">
        <!-- Breadcrumb -->
        <nav class="flex mb-6" aria-label="Breadcrumb">
            <ol class="flex items-center space-x-2">
                <li>
                    <a href="${pageContext.request.contextPath}/tickets" class="text-gray-400 hover:text-gray-500">Tickets</a>
                </li>
                <li class="flex items-center">
                    <i class="fas fa-chevron-right text-gray-400 mx-2 text-xs"></i>
                    <span class="text-gray-500">Ticket #${ticket.id}</span>
                </li>
            </ol>
        </nav>

        <div class="bg-white rounded-lg shadow overflow-hidden mb-6">
            <!-- Ticket Header -->
            <div class="px-6 py-5 border-b border-gray-200 flex justify-between items-start">
                <div>
                    <h1 class="text-2xl font-bold text-gray-900">${ticket.subject}</h1>
                    <div class="flex items-center mt-2">
                        <span class="px-2 py-1 text-xs font-medium bg-[#F4EFE6] text-[#57534E] rounded-full mr-2">${ticket.category}</span>
                        <c:choose>
                            <c:when test="${ticket.priority == 'HIGH'}">
                                <span class="px-2 py-1 text-xs font-medium bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90] rounded-full mr-2">High Priority</span>
                            </c:when>
                            <c:when test="${ticket.priority == 'MEDIUM'}">
                                <span class="px-2 py-1 text-xs font-medium bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] rounded-full mr-2">Medium Priority</span>
                            </c:when>
                            <c:when test="${ticket.priority == 'LOW'}">
                                <span class="px-2 py-1 text-xs font-medium bg-[#EAF6EF] text-[#1F5C39] dark:bg-[#16301F] dark:text-[#A8E0BF] rounded-full mr-2">Low Priority</span>
                            </c:when>
                        </c:choose>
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
                    </div>
                </div>
                <c:if test="${ticket.status != 'CLOSED'}">
                    <a href="${pageContext.request.contextPath}/tickets/${ticket.id}/edit"
                       class="inline-flex items-center px-3 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-xl text-gray-700 bg-white hover:bg-gray-50">
                        <i class="fas fa-edit mr-2"></i> Edit
                    </a>
                </c:if>
            </div>

            <!-- Ticket Details -->
            <div class="px-6 py-5">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                    <div>
                        <h3 class="text-sm font-medium text-gray-500">Created by</h3>
                        <p class="mt-1 text-sm text-gray-900">${ticket.createdBy.firstName} ${ticket.createdBy.lastName}</p>
                    </div>
                    <div>
                        <h3 class="text-sm font-medium text-gray-500">Created</h3>
                        <p class="mt-1 text-sm text-gray-900">${ticket.createdAt.toString().replace('T',' ').substring(0,16)}</p>
                    </div>
                    <div>
                        <h3 class="text-sm font-medium text-gray-500">Last updated</h3>
                        <p class="mt-1 text-sm text-gray-900">${ticket.updatedAt.toString().replace('T',' ').substring(0,16)}</p>
                    </div>
                    <c:if test="${not empty ticket.assignedTo}">
                        <div>
                            <h3 class="text-sm font-medium text-gray-500">Assigned to</h3>
                            <p class="mt-1 text-sm text-gray-900">${ticket.assignedTo.firstName} ${ticket.assignedTo.lastName}</p>
                        </div>
                    </c:if>
                </div>

                <!-- Description -->
                <div class="mb-6">
                    <h3 class="text-sm font-medium text-gray-500">Description</h3>
                    <div class="mt-1 prose prose-sm max-w-none">
                        <p class="text-gray-900">${ticket.description}</p>
                    </div>
                </div>

                <!-- Attachments -->
                <c:if test="${not empty ticket.attachments}">
                    <div>
                        <h3 class="text-sm font-medium text-gray-500">Attachments</h3>
                        <ul class="mt-1 border border-gray-200 rounded-xl divide-y divide-gray-200">
                            <c:forEach items="${ticket.attachments}" var="attachment">
                                <li class="pl-3 pr-4 py-3 flex items-center justify-between text-sm">
                                    <div class="w-0 flex-1 flex items-center">
                                        <i class="fas fa-paperclip flex-shrink-0 h-5 w-5 text-gray-400"></i>
                                        <span class="ml-2 flex-1 w-0 truncate">${attachment.fileName}</span>
                                    </div>
                                    <div class="ml-4 flex-shrink-0">
                                        <a href="${pageContext.request.contextPath}/tickets/${ticket.id}/attachments/${attachment.id}" class="font-medium text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">Download</a>
                                    </div>
                                </li>
                            </c:forEach>
                        </ul>
                    </div>
                </c:if>
            </div>
        </div>

        <!-- Ticket actions -->
        <c:set var="isManager" value="${currentUser.role == 'ADMINISTRATIVE_STAFF' or currentUser.role == 'SYSTEM_ADMINISTRATOR' or currentUser.role == 'MANAGEMENT'}" />
        <c:set var="isAssignedStaff" value="${(currentUser.role == 'LECTURER' or currentUser.role == 'SUPPORT_STAFF') and not empty ticket.assignedTo and ticket.assignedTo.id == currentUser.id}" />
        <c:set var="isOwnOpenTicket" value="${currentUser.role == 'STUDENT' and ticket.createdBy.id == currentUser.id and ticket.status == 'OPEN'}" />
        <c:set var="canUpdateStatus" value="${isManager or isAssignedStaff or currentUser.role == 'STUDENT' and ticket.createdBy.id == currentUser.id}" />
        <c:set var="canAssignTicket" value="${currentUser.role == 'SUPPORT_STAFF' or currentUser.role == 'ADMINISTRATIVE_STAFF' or currentUser.role == 'SYSTEM_ADMINISTRATOR'}" />
        <c:set var="canDeleteTicket" value="${isManager or isAssignedStaff or isOwnOpenTicket}" />
        <c:if test="${canUpdateStatus or canAssignTicket or canDeleteTicket}">
            <div class="bg-white rounded-lg shadow overflow-hidden mb-6">
                <div class="px-6 py-5 border-b border-gray-200">
                    <h2 class="text-lg font-medium text-gray-900">Ticket actions</h2>
                </div>
                <div class="px-6 py-5 space-y-6">
                    <c:if test="${canUpdateStatus}">
                        <c:choose>
                            <c:when test="${currentUser.role == 'STUDENT'}">
                                <c:if test="${ticket.status != 'CLOSED'}">
                                    <form action="${pageContext.request.contextPath}/tickets/${ticket.id}/update-status" method="post"
                                          onsubmit="return confirm('Close this ticket? You cannot reopen it yourself.');">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                        <input type="hidden" name="status" value="CLOSED"/>
                                        <button type="submit"
                                                class="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta">
                                            <i class="fas fa-check mr-2"></i> Close ticket
                                        </button>
                                    </form>
                                </c:if>
                            </c:when>
                            <c:otherwise>
                                <form action="${pageContext.request.contextPath}/tickets/${ticket.id}/update-status" method="post" class="flex items-end space-x-4">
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
                                            class="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta">
                                        Update status
                                    </button>
                                </form>
                            </c:otherwise>
                        </c:choose>
                    </c:if>
                    <c:if test="${canAssignTicket}">
                        <form action="${pageContext.request.contextPath}/tickets/${ticket.id}/assign" method="post" class="flex items-end space-x-4">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                            <div class="flex-1">
                                <label for="assigneeId" class="block text-sm font-medium text-gray-700 mb-1">Assign to</label>
                                <select id="assigneeId" name="assigneeId"
                                        class="w-full border border-gray-300 rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
                                    <option value="${currentUser.id}">Assign to me</option>
                                    <c:forEach items="${supportStaff}" var="staff">
                                        <option value="${staff.id}">${staff.firstName} ${staff.lastName}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <button type="submit"
                                    class="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta">
                                Assign
                            </button>
                        </form>
                    </c:if>
                    <c:if test="${canDeleteTicket}">
                        <form action="${pageContext.request.contextPath}/tickets/${ticket.id}/delete" method="post"
                              onsubmit="return confirm('Delete this ticket? This cannot be undone.');">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                            <button type="submit"
                                    class="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-xl text-white bg-red-600 hover:bg-red-700">
                                <i class="fas fa-trash mr-2"></i> Delete ticket
                            </button>
                        </form>
                    </c:if>
                </div>
            </div>
        </c:if>

        <!-- Replies -->
        <div class="bg-white rounded-lg shadow overflow-hidden mb-6">
            <div class="px-6 py-5 border-b border-gray-200">
                <h2 class="text-lg font-medium text-gray-900">Replies</h2>
            </div>
            <div class="divide-y divide-gray-200">
                <!-- Original Ticket -->
                <div class="px-6 py-5">
                    <div class="flex items-start space-x-4">
                        <div class="flex-shrink-0">
                            <div class="h-10 w-10 rounded-full bg-rose-100 dark:bg-rose-950/40 flex items-center justify-center">
                                <span class="font-medium text-rose-700 dark:text-rose-300">${ticket.createdBy.firstName.charAt(0)}${ticket.createdBy.lastName.charAt(0)}</span>
                            </div>
                        </div>
                        <div class="flex-1 min-w-0">
                            <div class="flex items-center justify-between">
                                <p class="text-sm font-medium text-gray-900">${ticket.createdBy.firstName} ${ticket.createdBy.lastName}</p>
                                <p class="text-sm text-gray-500">${ticket.createdAt.toString().replace('T',' ').substring(0,16)}</p>
                            </div>
                            <div class="mt-2 text-sm text-gray-700">
                                <p>${ticket.description}</p>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Replies -->
                <c:if test="${empty ticket.replies}">
                    <div class="px-6 py-5 text-sm text-gray-500">
                        No replies yet.
                    </div>
                </c:if>
                <c:forEach items="${ticket.replies}" var="reply">
                    <c:if test="${not reply.isInternalNote or currentUser.role == 'LECTURER' or currentUser.role == 'SUPPORT_STAFF' or currentUser.role == 'ADMINISTRATIVE_STAFF' or currentUser.role == 'SYSTEM_ADMINISTRATOR' or currentUser.role == 'MANAGEMENT'}">
                    <div class="px-6 py-5">
                        <div class="flex items-start space-x-4">
                            <div class="flex-shrink-0">
                                <div class="h-10 w-10 rounded-full bg-gray-100 flex items-center justify-center">
                                    <span class="font-medium text-gray-800">${reply.user.firstName.charAt(0)}${reply.user.lastName.charAt(0)}</span>
                                </div>
                            </div>
                            <div class="flex-1 min-w-0">
                                <div class="flex items-center justify-between">
                                    <p class="text-sm font-medium text-gray-900">${reply.user.firstName} ${reply.user.lastName}</p>
                                    <p class="text-sm text-gray-500">${reply.createdAt.toString().replace('T',' ').substring(0,16)}</p>
                                </div>
                                <div class="mt-2 text-sm text-gray-700">
                                    <p>${reply.message}</p>
                                </div>
                                <c:if test="${reply.isInternalNote}">
                                    <div class="mt-2">
                                        <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-medium bg-rose-100 text-rose-700 dark:bg-rose-950/40 dark:text-rose-300">
                                            <i class="fas fa-lock mr-1"></i> Internal note
                                        </span>
                                    </div>
                                </c:if>
                            </div>
                        </div>
                    </div>
                    </c:if>
                </c:forEach>
            </div>
        </div>

        <!-- Add a reply -->
        <c:if test="${ticket.status != 'CLOSED'}">
            <div class="bg-white rounded-lg shadow overflow-hidden">
                <div class="px-6 py-5 border-b border-gray-200">
                    <h2 class="text-lg font-medium text-gray-900">Add a reply</h2>
                </div>
                <div class="px-6 py-5">
                    <form action="${pageContext.request.contextPath}/tickets/${ticket.id}/reply" method="post">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                        <c:if test="${not empty templates}">
                            <div class="mb-4">
                                <label for="templateSelect" class="block text-sm font-medium text-gray-700 mb-1">Use a saved template</label>
                                <select id="templateSelect"
                                        class="w-full border border-gray-300 rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
                                    <option value="">-- Choose a template --</option>
                                    <c:forEach items="${templates}" var="template">
                                        <option value="${template.id}" data-content="<c:out value='${template.content}'/>">
                                            <c:out value="${template.title}"/>
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>
                        </c:if>
                        <div class="mb-4">
                            <label for="response" class="block text-sm font-medium text-gray-700 mb-1">Your reply</label>
                            <textarea id="response" name="note" required rows="4"
                                      class="mt-1 block w-full border border-gray-300 rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-primary focus:border-primary"
                                      placeholder="Write your reply here"></textarea>
                        </div>
                        <c:if test="${currentUser.role == 'SUPPORT_STAFF' || currentUser.role == 'ADMINISTRATIVE_STAFF'}">
                            <div class="flex items-center mb-4">
                                <input id="internal" name="internal" type="checkbox"
                                       class="h-4 w-4 text-primary focus:ring-primary border-gray-300 rounded">
                                <label for="internal" class="ml-2 block text-sm text-gray-900">
                                    Internal note (visible to staff only)
                                </label>
                            </div>
                        </c:if>
                        <div class="flex justify-end">
                            <button type="submit"
                                    class="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-primary">
                                Send reply
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </c:if>
    </div>
</main>

<script>
    // Insert the content of a saved response template into the reply box
    (function () {
        var select = document.getElementById('templateSelect');
        var textarea = document.getElementById('response');
        if (!select || !textarea) return;
        select.addEventListener('change', function () {
            var option = select.options[select.selectedIndex];
            var content = option ? option.getAttribute('data-content') : '';
            if (content) {
                textarea.value = content;
            }
        });
    })();
</script>

<jsp:include page="../fragments/footer.jsp"/>