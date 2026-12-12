<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<c:set var="formAction"><c:if test="${isNew}">/lecturer/materials</c:if><c:if test="${not isNew}">/lecturer/materials/${material.id}/edit</c:if></c:set>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="${isNew ? 'New lecture material' : 'Edit lecture material'} - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="max-w-3xl mx-auto">
        <div class="mb-8">
            <h1 class="text-3xl font-bold text-gray-900 dark:text-[#F5F1E8]">${isNew ? 'New lecture material' : 'Edit lecture material'}</h1>
            <p class="text-gray-600 dark:text-[#B7AE9F]">
                <c:choose>
                    <c:when test="${isNew}">Share a video, PDF, article or blog post with your students.</c:when>
                    <c:otherwise>Update the material. Students see the new version at once.</c:otherwise>
                </c:choose>
            </p>
        </div>

        <c:if test="${not empty error}">
            <div class="mb-6 rounded-xl border border-[#B3261E] bg-[#FBEAE8] dark:bg-[#3A1D1A] text-[#B3261E] dark:text-[#FF9A90] px-4 py-3 text-sm font-medium">
                <i class="fas fa-exclamation-circle mr-2"></i><c:out value="${error}"/>
            </div>
        </c:if>

        <div class="bg-white dark:bg-[#1D1A16] rounded-lg shadow overflow-hidden">
            <form:form method="POST" modelAttribute="materialForm" enctype="multipart/form-data" class="p-6"
                       action="${pageContext.request.contextPath}${formAction}">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <div class="grid grid-cols-1 gap-6">

                    <div>
                        <label for="materialType" class="block text-sm font-medium text-gray-700 dark:text-[#D8D0C2] mb-1">Type *</label>
                        <form:select path="materialType" id="materialType"
                                     class="mt-1 block w-full border border-gray-300 dark:border-[#332E26] dark:bg-[#26221C] dark:text-[#F5F1E8] rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-2 focus:ring-[#2F5BFF] focus:border-[#2F5BFF]">
                            <form:option value="">Select a type</form:option>
                            <form:option value="VIDEO">Video (link)</form:option>
                            <form:option value="PDF">PDF (upload a file)</form:option>
                            <form:option value="ARTICLE">Article (write in the description)</form:option>
                            <form:option value="BLOG">Blog (link)</form:option>
                        </form:select>
                        <form:errors path="materialType" class="text-red-500 text-xs italic mt-1"/>
                    </div>

                    <div>
                        <label for="title" class="block text-sm font-medium text-gray-700 dark:text-[#D8D0C2] mb-1">Title *</label>
                        <form:input path="title" type="text" id="title"
                                    class="mt-1 block w-full border border-gray-300 dark:border-[#332E26] dark:bg-[#26221C] dark:text-[#F5F1E8] rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-2 focus:ring-[#2F5BFF] focus:border-[#2F5BFF]"
                                    placeholder="Example: Introduction to calculus - week 1"/>
                        <form:errors path="title" class="text-red-500 text-xs italic mt-1"/>
                    </div>

                    <div id="linkField">
                        <label for="contentUrl" class="block text-sm font-medium text-gray-700 dark:text-[#D8D0C2] mb-1">
                            <span id="linkLabel">Link</span>
                        </label>
                        <form:input path="contentUrl" type="url" id="contentUrl"
                                    class="mt-1 block w-full border border-gray-300 dark:border-[#332E26] dark:bg-[#26221C] dark:text-[#F5F1E8] rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-2 focus:ring-[#2F5BFF] focus:border-[#2F5BFF]"
                                    placeholder="https://www.youtube.com/watch?v=..."/>
                        <p class="mt-1 text-xs text-gray-500 dark:text-[#948C7E]" id="linkHint">For a video, paste the YouTube (or other video) link. For a blog, paste the blog post link. A YouTube video that is deleted or private will not save.</p>
                        <form:errors path="contentUrl" class="text-red-500 text-xs italic mt-1"/>
                    </div>

                    <div id="fileField">
                        <label for="file" class="block text-sm font-medium text-gray-700 dark:text-[#D8D0C2] mb-1">PDF file</label>
                        <input type="file" id="file" name="file" accept=".pdf,application/pdf"
                               class="mt-1 block w-full text-sm text-gray-700 dark:text-[#D8D0C2] border border-gray-300 dark:border-[#332E26] dark:bg-[#26221C] rounded-xl py-2 px-3">
                        <c:choose>
                            <c:when test="${not empty material.fileName}">
                                <p class="mt-1 text-xs text-gray-500 dark:text-[#948C7E]">
                                    Current file: <span class="font-medium"><c:out value="${material.fileName}"/></span>. Choose a new file only to replace it.
                                </p>
                            </c:when>
                            <c:otherwise>
                                <p class="mt-1 text-xs text-gray-500 dark:text-[#948C7E]">Upload the PDF file (up to 10 MB).</p>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div>
                        <label for="subject" class="block text-sm font-medium text-gray-700 dark:text-[#D8D0C2] mb-1">Subject</label>
                        <form:input path="subject" type="text" id="subject"
                                    class="mt-1 block w-full border border-gray-300 dark:border-[#332E26] dark:bg-[#26221C] dark:text-[#F5F1E8] rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-2 focus:ring-[#2F5BFF] focus:border-[#2F5BFF]"
                                    placeholder="Example: Mathematics, Computer Science, Physics"/>
                        <form:errors path="subject" class="text-red-500 text-xs italic mt-1"/>
                    </div>

                    <div>
                        <label for="keywords" class="block text-sm font-medium text-gray-700 dark:text-[#D8D0C2] mb-1">Keywords</label>
                        <form:input path="keywords" type="text" id="keywords"
                                    class="mt-1 block w-full border border-gray-300 dark:border-[#332E26] dark:bg-[#26221C] dark:text-[#F5F1E8] rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-2 focus:ring-[#2F5BFF] focus:border-[#2F5BFF]"
                                    placeholder="calculus, integration, exam tips"/>
                        <p class="mt-1 text-xs text-gray-500 dark:text-[#948C7E]">Separate keywords with commas. Students find the material with these words.</p>
                        <form:errors path="keywords" class="text-red-500 text-xs italic mt-1"/>
                    </div>

                    <div>
                        <label for="description" class="block text-sm font-medium text-gray-700 dark:text-[#D8D0C2] mb-1">
                            <span id="descLabel">Description *</span>
                        </label>
                        <form:textarea path="description" id="description" rows="6"
                                       class="mt-1 block w-full border border-gray-300 dark:border-[#332E26] dark:bg-[#26221C] dark:text-[#F5F1E8] rounded-xl shadow-sm py-2 px-3 focus:outline-none focus:ring-2 focus:ring-[#2F5BFF] focus:border-[#2F5BFF]"
                                       placeholder="What is this material about? For an article, write the full article here."></form:textarea>
                        <form:errors path="description" class="text-red-500 text-xs italic mt-1"/>
                    </div>
                </div>

                <div class="mt-8 flex flex-col-reverse sm:flex-row justify-end gap-3">
                    <a href="${pageContext.request.contextPath}/lecturer/materials"
                       class="inline-flex justify-center bg-white dark:bg-[#26221C] py-2 px-4 border border-gray-300 dark:border-[#332E26] rounded-xl shadow-sm text-sm font-medium text-gray-700 dark:text-[#F5F1E8] hover:bg-gray-50 dark:hover:bg-[#3A342A]">
                        Cancel
                    </a>
                    <button type="submit"
                            class="inline-flex justify-center py-2 px-4 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta">
                        ${isNew ? 'Create material' : 'Save changes'}
                    </button>
                </div>
            </form:form>
        </div>
    </div>
</main>

<script>
    // Show only the field the selected type needs.
    (function () {
        var typeSelect = document.getElementById('materialType');
        var linkField = document.getElementById('linkField');
        var fileField = document.getElementById('fileField');
        var linkLabel = document.getElementById('linkLabel');
        var descLabel = document.getElementById('descLabel');

        function refresh() {
            var t = typeSelect.value;
            linkField.style.display = (t === 'VIDEO' || t === 'BLOG') ? '' : 'none';
            fileField.style.display = (t === 'PDF') ? '' : 'none';
            linkLabel.textContent = t === 'VIDEO' ? 'Video link *' : 'Blog link *';
            descLabel.textContent = t === 'ARTICLE' ? 'Article *' : 'Description *';
        }

        if (typeSelect) {
            typeSelect.addEventListener('change', refresh);
            refresh();
        }
    })();
</script>

<jsp:include page="../fragments/footer.jsp"/>
