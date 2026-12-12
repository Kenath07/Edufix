<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="${material.title} - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <a href="${pageContext.request.contextPath}/lectures" class="inline-flex items-center text-sm font-medium text-[#2F5BFF] dark:text-[#7C97FF] hover:underline mb-6">
        <i class="fas fa-arrow-left mr-2"></i>All lecture materials
    </a>

    <div class="surface-card rounded-xl p-6 sm:p-8">
        <div class="flex flex-wrap items-center gap-2 mb-4">
            <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-bold bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A]">
                <c:choose>
                    <c:when test="${material.materialType == 'VIDEO'}"><i class="fas fa-play-circle"></i> Video</c:when>
                    <c:when test="${material.materialType == 'PDF'}"><i class="fas fa-file-pdf"></i> PDF</c:when>
                    <c:when test="${material.materialType == 'BLOG'}"><i class="fas fa-pen"></i> Blog</c:when>
                    <c:otherwise><i class="fas fa-file-alt"></i> Article</c:otherwise>
                </c:choose>
            </span>
            <c:if test="${not empty material.subject}">
                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF]">
                    <i class="fas fa-book"></i><c:out value="${material.subject}"/>
                </span>
            </c:if>
            <c:if test="${not empty material.createdAt}">
                <span class="text-xs text-[#948C7E]">Published ${fn:substring(material.createdAt, 0, 10)}</span>
            </c:if>
        </div>

        <h1 class="font-display text-2xl sm:text-3xl font-extrabold text-[#1C1B19] dark:text-[#F5F1E8] leading-tight">
            <c:out value="${material.title}"/>
        </h1>

        <div class="flex items-center gap-3 mt-4 pb-5 border-b border-[#E6DFD3] dark:border-[#332E26]">
            <span class="h-9 w-9 rounded-full bg-[#1C1B19] dark:bg-[#F6A81C] text-white dark:text-[#241A05] flex items-center justify-center text-sm font-bold uppercase shrink-0">
                ${fn:substring(material.lecturer.firstName, 0, 1)}
            </span>
            <div class="min-w-0">
                <p class="text-sm font-semibold text-[#1C1B19] dark:text-[#F5F1E8]"><c:out value="${material.lecturer.firstName} ${material.lecturer.lastName}"/></p>
                <p class="text-xs text-[#948C7E]">Lecturer</p>
            </div>
        </div>

        <!-- Video -->
        <c:if test="${material.materialType == 'VIDEO'}">
            <div class="mt-6">
                <c:choose>
                    <c:when test="${not empty material.youtubeEmbedUrl}">
                        <div class="relative w-full overflow-hidden rounded-xl border border-[#E6DFD3] dark:border-[#332E26]" style="aspect-ratio: 16/9;">
                            <iframe class="absolute inset-0 h-full w-full" src="<c:out value='${material.youtubeEmbedUrl}'/>" title="Lecture video" frameborder="0"
                                    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe>
                        </div>
                    </c:when>
                    <c:when test="${not empty material.contentUrl}">
                        <a href="<c:out value='${material.contentUrl}'/>" target="_blank" rel="noopener noreferrer"
                           class="btn-gold-cta inline-flex items-center px-5 py-3 text-sm font-semibold">
                            <i class="fas fa-play-circle mr-2"></i>Watch the video
                        </a>
                    </c:when>
                </c:choose>
            </div>
        </c:if>

        <!-- PDF -->
        <c:if test="${material.materialType == 'PDF'}">
            <div class="mt-6 rounded-xl border border-[#E6DFD3] dark:border-[#332E26] p-5 flex flex-col sm:flex-row sm:items-center gap-4">
                <div class="h-12 w-12 rounded-xl bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90] flex items-center justify-center text-2xl shrink-0">
                    <i class="fas fa-file-pdf"></i>
                </div>
                <div class="min-w-0 flex-1">
                    <p class="text-sm font-semibold text-[#1C1B19] dark:text-[#F5F1E8] truncate"><c:out value="${material.fileName}"/></p>
                    <p class="text-xs text-[#948C7E]">PDF document shared by the lecturer</p>
                </div>
                <div class="flex flex-wrap gap-2 shrink-0">
                    <a href="${pageContext.request.contextPath}/lectures/${material.id}/file" target="_blank" rel="noopener noreferrer"
                       class="btn-gold-cta inline-flex items-center px-4 py-2.5 text-sm font-semibold whitespace-nowrap">
                        <i class="fas fa-eye mr-2"></i>Open PDF
                    </a>
                    <a href="${pageContext.request.contextPath}/lectures/${material.id}/file?download=1" download
                       class="inline-flex items-center px-4 py-2.5 rounded-xl border border-[#E6DFD3] dark:border-[#332E26] text-sm font-medium text-[#1C1B19] dark:text-[#F5F1E8] hover:bg-[#F4EFE6] dark:hover:bg-[#26221C] whitespace-nowrap">
                        <i class="fas fa-download mr-2"></i>Download
                    </a>
                </div>
            </div>
        </c:if>

        <!-- Blog link -->
        <c:if test="${material.materialType == 'BLOG' and not empty material.contentUrl}">
            <div class="mt-6">
                <a href="<c:out value='${material.contentUrl}'/>" target="_blank" rel="noopener noreferrer"
                   class="btn-gold-cta inline-flex items-center px-5 py-3 text-sm font-semibold">
                    <i class="fas fa-pen mr-2"></i>Read the blog post
                </a>
            </div>
        </c:if>

        <!-- Description / article body -->
        <div class="mt-6 text-[15px] leading-relaxed text-[#3A352D] dark:text-[#D8D0C2] whitespace-pre-wrap break-words"><c:out value="${material.description}"/></div>

        <!-- Keywords -->
        <c:if test="${not empty material.keywordList}">
            <div class="mt-8 pt-5 border-t border-[#E6DFD3] dark:border-[#332E26]">
                <p class="text-xs font-bold uppercase tracking-wide text-[#948C7E] mb-2">Keywords</p>
                <div class="flex flex-wrap gap-1.5">
                    <c:forEach items="${material.keywordList}" var="kw">
                        <a href="${pageContext.request.contextPath}/lectures?q=${fn:escapeXml(kw)}"
                           class="px-2.5 py-1 rounded-full text-xs font-medium bg-[#E9EDFF] text-[#2F5BFF] dark:bg-[#1E2540] dark:text-[#7C97FF] hover:underline"><c:out value="${kw}"/></a>
                    </c:forEach>
                </div>
            </div>
        </c:if>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
