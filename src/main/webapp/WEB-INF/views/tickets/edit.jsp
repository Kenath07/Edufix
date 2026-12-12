<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Edit Ticket - EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="max-w-3xl mx-auto">
        <!-- Breadcrumb -->
        <nav class="flex mb-6" aria-label="Breadcrumb">
            <ol class="flex items-center space-x-2">
                <li>
                    <a href="${pageContext.request.contextPath}/tickets" class="text-gray-400 hover:text-gray-500">Tickets</a>
                </li>
                <li class="flex items-center">
                    <i class="fas fa-chevron-right text-gray-400 mx-2 text-xs"></i>
                    <a href="${pageContext.request.contextPath}/tickets/${ticket.id}" class="text-gray-400 hover:text-gray-500">Ticket #${ticket.id}</a>
                </li>
                <li class="flex items-center">
                    <i class="fas fa-chevron-right text-gray-400 mx-2 text-xs"></i>
                    <span class="text-gray-500">Edit</span>
                </li>
            </ol>
        </nav>

        <div class="mb-8">
            <h1 class="text-3xl font-bold text-gray-900">Edit Ticket</h1>
            <p class="text-gray-600">Change the details of your request</p>
        </div>

        <div class="bg-white rounded-lg shadow overflow-hidden">
            <form:form method="POST" modelAttribute="ticket" class="p-6">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <div class="grid grid-cols-1 gap-6">
                    <!-- Subject -->
                    <div>
                        <label for="title" class="block text-sm font-medium text-gray-700 mb-1">Subject *</label>
                        <form:input path="title" type="text" id="title"
                                    class="mt-1 block w-full border border-gray-300 rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-primary focus:border-primary"
                                    placeholder="Short title for your problem"/>
                        <form:errors path="title" class="text-red-500 text-xs italic mt-1" />
                    </div>

                    <!-- Category -->
                    <div>
                        <label for="category" class="block text-sm font-medium text-gray-700 mb-1">Category *</label>
                        <form:select path="category" id="category"
                                     class="mt-1 block w-full border border-gray-300 rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-primary focus:border-primary">
                            <form:option value="">Select a category</form:option>
                            <form:option value="ACADEMIC">Academic</form:option>
                            <form:option value="ADMINISTRATIVE">Administrative</form:option>
                            <form:option value="TECHNICAL">Technical</form:option>
                            <form:option value="FINANCIAL">Financial</form:option>
                            <form:option value="OTHER">Other</form:option>
                        </form:select>
                        <form:errors path="category" class="text-red-500 text-xs italic mt-1" />
                    </div>

                    <!-- Priority -->
                    <div>
                        <label for="priority" class="block text-sm font-medium text-gray-700 mb-1">Priority *</label>
                        <form:select path="priority" id="priority"
                                     class="mt-1 block w-full border border-gray-300 rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-primary focus:border-primary">
                            <form:option value="">Select priority level</form:option>
                            <form:option value="LOW">Low</form:option>
                            <form:option value="MEDIUM">Medium</form:option>
                            <form:option value="HIGH">High</form:option>
                        </form:select>
                        <form:errors path="priority" class="text-red-500 text-xs italic mt-1" />
                    </div>

                    <!-- Description -->
                    <div>
                        <label for="description" class="block text-sm font-medium text-gray-700 mb-1">Description *</label>
                        <form:textarea path="description" id="description" rows="6"
                                       class="mt-1 block w-full border border-gray-300 rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-primary focus:border-primary"
                                       placeholder="Describe the problem and what you already tried"></form:textarea>
                        <form:errors path="description" class="text-red-500 text-xs italic mt-1" />
                    </div>

                    <!-- Status (for staff only) -->
                    <c:if test="${currentUser.role == 'SUPPORT_STAFF' || currentUser.role == 'ADMINISTRATIVE_STAFF'}">
                        <div>
                            <label for="status" class="block text-sm font-medium text-gray-700 mb-1">Status</label>
                            <form:select path="status" id="status"
                                         class="mt-1 block w-full border border-gray-300 rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-primary focus:border-primary">
                                <form:option value="OPEN">Open</form:option>
                                <form:option value="IN_PROGRESS">In Progress</form:option>
                                <form:option value="RESOLVED">Resolved</form:option>
                                <form:option value="CLOSED">Closed</form:option>
                            </form:select>
                        </div>
                    </c:if>

                    <!-- File Attachment -->
                    <div>
                        <label class="block text-sm font-medium text-gray-700 mb-1">Attachments</label>
                        <c:if test="${not empty ticket.attachments}">
                            <ul class="mb-4 border border-gray-200 rounded-xl divide-y divide-gray-200">
                                <c:forEach items="${ticket.attachments}" var="attachment">
                                    <li class="pl-3 pr-4 py-3 flex items-center justify-between text-sm">
                                        <div class="w-0 flex-1 flex items-center">
                                            <i class="fas fa-paperclip flex-shrink-0 h-5 w-5 text-gray-400"></i>
                                            <span class="ml-2 flex-1 w-0 truncate">${attachment.fileName}</span>
                                        </div>
                                        <div class="ml-4 flex-shrink-0">
                                            <a href="#" class="font-medium text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">Download</a>
                                            <button type="button" class="ml-2 text-red-600 hover:text-rose-900 dark:text-rose-200">Remove</button>
                                        </div>
                                    </li>
                                </c:forEach>
                            </ul>
                        </c:if>

                        <div class="mt-1 flex justify-center px-6 pt-5 pb-6 border-2 border-gray-300 border-dashed rounded-xl">
                            <div class="space-y-1 text-center">
                                <div class="flex text-sm text-gray-600">
                                    <label for="file-upload" class="relative cursor-pointer bg-white rounded-xl font-medium text-[#2F5BFF] dark:text-[#7C97FF] hover:underline focus-within:outline-none">
                                        <span>Upload a file</span>
                                        <input id="file-upload" name="file-upload" type="file" class="sr-only" multiple>
                                    </label>
                                    <p class="pl-1">or drag and drop</p>
                                </div>
                                <p class="text-xs text-gray-500">PNG, JPG, PDF up to 10MB</p>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="mt-8 flex justify-end space-x-3">
                    <a href="${pageContext.request.contextPath}/tickets/${ticket.id}"
                       class="bg-white py-2 px-4 border border-gray-300 rounded-xl shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-primary">
                        Cancel
                    </a>
                    <button type="submit"
                            class="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-primary">
                        Save changes
                    </button>
                </div>
            </form:form>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>