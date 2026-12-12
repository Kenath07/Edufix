<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Create a ticket - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="max-w-3xl mx-auto">
        <div class="mb-8">
            <h1 class="text-3xl font-bold text-gray-900">Create a ticket</h1>
            <p class="text-gray-600">Tell us what you need help with</p>
        </div>

        <div class="bg-white rounded-lg shadow overflow-hidden">
            <form:form method="POST" modelAttribute="ticketDto" enctype="multipart/form-data" class="p-6">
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

                    <!-- File Attachment -->
                    <div>
                        <label for="file" class="block text-sm font-medium text-gray-700 mb-1">Attachment (optional)</label>
                        <input type="file" id="file" name="file"
                               class="mt-1 block w-full text-sm text-gray-700 border border-gray-300 rounded-xl py-2 px-3 bg-white">
                        <p class="mt-1 text-xs text-gray-500">Up to 10 MB.</p>
                    </div>
                </div>

                <div class="mt-8 flex justify-end space-x-3">
                    <a href="${pageContext.request.contextPath}/tickets"
                       class="bg-white py-2 px-4 border border-gray-300 rounded-xl shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-primary">
                        Cancel
                    </a>
                    <button type="submit"
                            class="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-primary">
                        Create a ticket
                    </button>
                </div>
            </form:form>
        </div>

        <!-- Help Section -->
        <div class="mt-8 bg-amber-50 dark:bg-amber-950/30 rounded-2xl border border-amber-200/70 dark:border-amber-500/20 p-6">
            <h3 class="text-lg font-semibold text-amber-900 dark:text-amber-200 mb-4 flex items-center">
                <i class="fas fa-info-circle mr-2"></i> Before you send
            </h3>
            <ul class="space-y-2 text-amber-800 dark:text-amber-100/90">
                <li class="flex items-start">
                    <i class="fas fa-check-circle text-amber-500 mt-1 mr-2"></i>
                    <span>Describe the problem in detail</span>
                </li>
                <li class="flex items-start">
                    <i class="fas fa-check-circle text-amber-500 mt-1 mr-2"></i>
                    <span>Add any error message you saw</span>
                </li>
                <li class="flex items-start">
                    <i class="fas fa-check-circle text-amber-500 mt-1 mr-2"></i>
                    <span>Attach a screenshot or document if it helps</span>
                </li>
                <li class="flex items-start">
                    <i class="fas fa-check-circle text-amber-500 mt-1 mr-2"></i>
                    <span>Choose the right priority</span>
                </li>
            </ul>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>