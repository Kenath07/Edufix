<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Lectures - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-6">
        <p class="eyebrow mb-2">Lecture materials</p>
        <h1 class="font-display text-3xl font-extrabold text-[#1C1B19] dark:text-[#F5F1E8]">Lectures</h1>
        <p class="text-sm text-[#6B6459] dark:text-[#B7AE9F] mt-1">
            Videos, PDFs, articles and blog posts shared by lecturers. Search by title, subject, keyword or lecturer name. No sign-in is needed to read.
        </p>
    </div>

    <!-- Search -->
    <form method="GET" action="${pageContext.request.contextPath}/lectures" class="surface-card rounded-xl p-4 mb-6">
        <input type="hidden" name="type" value="${selectedType}">
        <div class="flex flex-col sm:flex-row gap-3">
            <div class="relative flex-1">
                <i class="fas fa-search absolute left-3 top-1/2 -translate-y-1/2 text-[#948C7E]"></i>
                <input type="text" name="q" value="<c:out value='${searchQuery}'/>"
                       placeholder="Search by title, subject, keyword or lecturer name"
                       class="w-full rounded-xl border border-[#E6DFD3] dark:border-[#332E26] dark:bg-[#26221C] py-2.5 pl-10 pr-3 text-sm text-[#1C1B19] dark:text-[#F5F1E8] focus:outline-none focus:ring-2 focus:ring-[#2F5BFF] focus:border-[#2F5BFF]"
                       aria-label="Search lecture materials">
            </div>
            <button type="submit" class="btn-gold-cta px-5 py-2.5 text-sm font-semibold whitespace-nowrap shrink-0">
                <i class="fas fa-search mr-2"></i>Search
            </button>
            <c:if test="${not empty searchQuery or not empty selectedType}">
                <a href="${pageContext.request.contextPath}/lectures"
                   class="inline-flex items-center justify-center px-4 py-2.5 rounded-xl border border-[#E6DFD3] dark:border-[#332E26] text-sm font-medium text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C] whitespace-nowrap shrink-0">
                    Clear
                </a>
            </c:if>
        </div>
    </form>

    <!-- Type filter chips -->
    <div class="flex flex-wrap items-center gap-2 mb-6">
        <a href="${pageContext.request.contextPath}/lectures<c:if test='${not empty searchQuery}'>?q=${fn:escapeXml(fn:replace(searchQuery, " ", "%20"))}</c:if>"
           class="px-3 py-1.5 rounded-full text-xs font-semibold border ${empty selectedType ? 'bg-[#1C1B19] text-white dark:bg-[#F6A81C] dark:text-[#241A05] border-[#1C1B19] dark:border-[#F6A81C]' : 'border-[#E6DFD3] dark:border-[#332E26] text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]'}">
            All
        </a>
        <c:forEach items="${types}" var="t">
            <a href="${pageContext.request.contextPath}/lectures?type=${t}<c:if test='${not empty searchQuery}'>&amp;q=${fn:escapeXml(fn:replace(searchQuery, " ", "%20"))}</c:if>"
               class="px-3 py-1.5 rounded-full text-xs font-semibold border ${selectedType == t ? 'bg-[#1C1B19] text-white dark:bg-[#F6A81C] dark:text-[#241A05] border-[#1C1B19] dark:border-[#F6A81C]' : 'border-[#E6DFD3] dark:border-[#332E26] text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C]'}">
                ${t.label}
            </a>
        </c:forEach>
        <span class="text-xs text-[#948C7E] ml-1">${materials.size()} material${materials.size() == 1 ? '' : 's'} found</span>
    </div>

    <!-- Results -->
    <c:choose>
        <c:when test="${empty materials}">
            <div class="surface-card rounded-xl p-10 text-center">
                <div class="h-12 w-12 mx-auto rounded-xl bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] flex items-center justify-center text-xl mb-4">
                    <i class="fas fa-book-open"></i>
                </div>
                <h2 class="font-display text-lg font-bold text-[#1C1B19] dark:text-[#F5F1E8]">No lecture materials found</h2>
                <p class="text-sm text-[#6B6459] dark:text-[#B7AE9F] mt-1">
                    <c:choose>
                        <c:when test="${not empty searchQuery}">Nothing matches your search. Try another keyword or subject.</c:when>
                        <c:otherwise>Lecturers have not published anything yet.</c:otherwise>
                    </c:choose>
                </p>
                <c:if test="${not empty searchQuery or not empty selectedType}">
                    <a href="${pageContext.request.contextPath}/lectures" class="inline-block mt-4 text-sm font-medium text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">Show all materials</a>
                </c:if>
            </div>
        </c:when>
        <c:otherwise>
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
                <c:forEach items="${materials}" var="material">
                    <a href="${pageContext.request.contextPath}/lectures/${material.id}"
                       class="surface-card rounded-xl p-5 hover:-translate-y-0.5 transition-transform flex flex-col">
                        <div class="flex items-center justify-between gap-2 mb-3">
                            <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-bold bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                                <c:choose>
                                    <c:when test="${material.materialType == 'VIDEO'}"><i class="fas fa-play-circle"></i> Video</c:when>
                                    <c:when test="${material.materialType == 'PDF'}"><i class="fas fa-file-pdf"></i> PDF</c:when>
                                    <c:when test="${material.materialType == 'BLOG'}"><i class="fas fa-pen"></i> Blog</c:when>
                                    <c:otherwise><i class="fas fa-file-alt"></i> Article</c:otherwise>
                                </c:choose>
                            </span>
                            <span class="text-[11px] text-[#948C7E] whitespace-nowrap">
                                <c:if test="${not empty material.createdAt}">${fn:substring(material.createdAt, 0, 10)}</c:if>
                            </span>
                        </div>

                        <h3 class="font-display text-base font-bold text-[#1C1B19] dark:text-[#F5F1E8] leading-snug">
                            <c:out value="${material.title}"/>
                        </h3>

                        <p class="text-sm text-[#6B6459] dark:text-[#B7AE9F] leading-relaxed mt-2 line-clamp-3">
                            <c:out value="${fn:substring(material.description, 0, 160)}"/><c:if test="${fn:length(material.description) > 160}">…</c:if>
                        </p>

                        <div class="mt-4 space-y-1 text-xs text-[#6B6459] dark:text-[#B7AE9F]">
                            <c:if test="${not empty material.subject}">
                                <p><i class="fas fa-book mr-1.5 text-[#D98A05]"></i><c:out value="${material.subject}"/></p>
                            </c:if>
                            <p><i class="fas fa-chalkboard-teacher mr-1.5 text-[#D98A05]"></i><c:out value="${material.lecturer.firstName} ${material.lecturer.lastName}"/></p>
                        </div>

                        <div class="mt-4 flex flex-wrap gap-1.5">
                            <c:forEach items="${material.keywordList}" var="kw">
                                <span class="px-2 py-0.5 rounded-full text-[11px] font-medium bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]"><c:out value="${kw}"/></span>
                            </c:forEach>
                        </div>

                        <span class="mt-auto pt-4 inline-flex items-center text-sm font-semibold text-[#2F5BFF] dark:text-[#7C97FF]">
                            Read material <i class="fas fa-arrow-right ml-2 text-xs"></i>
                        </span>
                    </a>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</main>

<jsp:include page="../fragments/footer.jsp"/>
