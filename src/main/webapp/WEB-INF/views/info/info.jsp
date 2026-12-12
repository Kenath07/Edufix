<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 flex-1 w-full">
    <div class="max-w-3xl mx-auto bg-white rounded-lg shadow p-8">
        <c:choose>
            <c:when test="${infoPage == 'about'}">
                <h1 class="text-3xl font-bold text-gray-900 mb-4">About EduFix</h1>
                <p class="text-gray-700 mb-4">EduFix Support Desk is the support system for our institution. Students, lecturers and staff use it to send, track and solve support requests.</p>
                <p class="text-gray-700 mb-4">You can create a ticket for academic, administrative, technical or financial problems. Our support team replies on the same page, so you can follow the progress.</p>
            </c:when>
            <c:when test="${infoPage == 'faq'}">
                <h1 class="text-3xl font-bold text-gray-900 mb-4">Common questions</h1>
                <div class="space-y-4 text-gray-700">
                    <div>
                        <h2 class="font-semibold text-gray-900">How do I create a ticket?</h2>
                        <p>Log in, open "New ticket", fill in the subject, category, priority and description, then select "Create ticket".</p>
                    </div>
                    <div>
                        <h2 class="font-semibold text-gray-900">How do I know when I get a reply?</h2>
                        <p>Open your ticket to read the replies. We also send an email when the status changes.</p>
                    </div>
                    <div>
                        <h2 class="font-semibold text-gray-900">Can I attach a file?</h2>
                        <p>Yes. Use the attachment field on the ticket form. The limit is 10 MB for each file.</p>
                    </div>
                    <div>
                        <h2 class="font-semibold text-gray-900">Can I change my password?</h2>
                        <p>Yes. Log in, open the user menu and choose "Settings".</p>
                    </div>
                </div>
            </c:when>
            <c:when test="${infoPage == 'contact'}">
                <h1 class="text-3xl font-bold text-gray-900 mb-4">Contact</h1>
                <ul class="text-gray-700 space-y-3">
                    <li><i class="fas fa-map-marker-alt mr-2 text-gray-400"></i>123 Education Street, Colombo</li>
                    <li><i class="fas fa-phone mr-2 text-gray-400"></i>+94 11 234 5678</li>
                    <li><i class="fas fa-envelope mr-2 text-gray-400"></i>support@edufix.lk</li>
                    <li><i class="fas fa-clock mr-2 text-gray-400"></i>Monday to Friday, 8:00 to 18:00</li>
                </ul>
                <p class="text-gray-700 mt-6">For the fastest answer, create a ticket.</p>
            </c:when>
            <c:when test="${infoPage == 'privacy'}">
                <h1 class="text-3xl font-bold text-gray-900 mb-4">Privacy policy</h1>
                <div class="text-gray-700 space-y-3">
                    <p>We collect only the data that the helpdesk needs: your name, username, email address and your support tickets.</p>
                    <p>Your password is stored as a BCrypt hash. We never store the plain password.</p>
                    <p>Your tickets are visible to you and to the staff who must solve them. Files you upload are stored on this server.</p>
                </div>
            </c:when>
            <c:when test="${infoPage == 'terms'}">
                <h1 class="text-3xl font-bold text-gray-900 mb-4">Terms of service</h1>
                <div class="text-gray-700 space-y-3">
                    <p>Use this system only for real support requests. Do not upload illegal content or content that you do not own.</p>
                    <p>Keep your password private. You are responsible for the tickets you create with your account.</p>
                    <p>The support team can change a ticket status or close a ticket when the problem is solved.</p>
                </div>
            </c:when>
        </c:choose>

        <div class="mt-8 border-t border-gray-200 pt-6">
            <a href="${pageContext.request.contextPath}/" class="text-[#2F5BFF] dark:text-[#7C97FF] hover:underline">
                <i class="fas fa-arrow-left mr-2"></i>Back to home
            </a>
        </div>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
