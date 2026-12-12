<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Create account - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="flex-1 flex items-center justify-center py-10 px-4 sm:px-6 lg:px-8">
    <div class="max-w-lg w-full surface-card rounded-2xl p-8 sm:p-10">
        <p class="eyebrow mb-3">Join EduFix</p>
        <h1 class="font-display text-3xl font-extrabold text-[#1C1B19] dark:text-[#F5F1E8]">Create your account</h1>
        <p class="mt-2 text-sm text-[#6B6459] dark:text-[#B7AE9F]">
            It is free. You can send a ticket right after you sign up.
        </p>

        <c:if test="${not empty error}">
            <div class="mt-5 bg-[#FBEAE8] dark:bg-[#3A1D1A] border-l-4 border-[#B3261E] p-4 rounded-md" role="alert">
                <div class="flex items-center">
                    <i class="fas fa-exclamation-circle text-[#B3261E] dark:text-[#FF9A90] mr-2.5"></i>
                    <p class="text-sm text-[#8C1D18] dark:text-[#FFB4AB]">${error}</p>
                </div>
            </div>
        </c:if>

        <form:form method="POST" modelAttribute="user" class="mt-6 space-y-4" novalidate="novalidate">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                    <label for="firstName">First name *</label>
                    <form:input path="firstName" type="text" id="firstName" placeholder="First name"/>
                    <form:errors path="firstName" class="text-[#B3261E] text-xs mt-1 block"/>
                </div>
                <div>
                    <label for="lastName">Last name *</label>
                    <form:input path="lastName" type="text" id="lastName" placeholder="Last name"/>
                    <form:errors path="lastName" class="text-[#B3261E] text-xs mt-1 block"/>
                </div>
            </div>

            <div>
                <label for="username">Username *</label>
                <form:input path="username" type="text" id="username" placeholder="Choose a username"/>
                <form:errors path="username" class="text-[#B3261E] text-xs mt-1 block"/>
            </div>

            <div>
                <label for="email">Email address *</label>
                <form:input path="email" type="email" id="email" placeholder="you@example.com"/>
                <form:errors path="email" class="text-[#B3261E] text-xs mt-1 block"/>
            </div>

            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                    <label for="password">Password *</label>
                    <div class="relative">
                        <form:input path="password" type="password" id="password" placeholder="At least 6 characters"/>
                        <button type="button" onclick="togglePassword('password')" aria-label="Show password"
                                class="absolute inset-y-0 right-0 pr-3 flex items-center text-[#948C7E] hover:text-[#1C1B19]">
                            <i class="fas fa-eye text-xs"></i>
                        </button>
                    </div>
                    <form:errors path="password" class="text-[#B3261E] text-xs mt-1 block"/>
                </div>

                <div>
                    <label for="confirmPassword">Confirm password *</label>
                    <div class="relative">
                        <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Enter it again"/>
                        <button type="button" onclick="togglePassword('confirmPassword')" aria-label="Show password"
                                class="absolute inset-y-0 right-0 pr-3 flex items-center text-[#948C7E] hover:text-[#1C1B19]">
                            <i class="fas fa-eye text-xs"></i>
                        </button>
                    </div>
                </div>
            </div>

            <div class="flex items-start text-sm text-[#6B6459] dark:text-[#B7AE9F]">
                <input id="terms" name="terms" type="checkbox"
                       class="h-4 w-4 mt-0.5 text-[#F6A81C] focus:ring-[#F6A81C] border-[#D6CCBC] rounded mr-2">
                <label for="terms" class="mb-0">I accept the terms of service and the privacy policy.</label>
            </div>

            <button type="submit"
                    class="w-full btn-gold-cta py-3 px-4 text-sm font-semibold flex items-center justify-center">
                <i class="fas fa-user-plus mr-2"></i>
                <span>Create account</span>
            </button>

            <p class="text-center text-sm text-[#6B6459] dark:text-[#B7AE9F]">
                Already have an account?
                <a href="${pageContext.request.contextPath}/login" class="font-semibold text-[#2F5BFF] dark:text-[#7C97FF] hover:underline ml-1">
                    Sign in
                </a>
            </p>
        </form:form>
    </div>
</main>

<!-- Validation dialog -->
<div id="form-dialog" class="hidden fixed inset-0 z-50 items-center justify-center bg-[#1C1B19]/55 p-4"
     role="dialog" aria-modal="true" aria-labelledby="form-dialog-title" aria-describedby="form-dialog-message">
    <div class="surface-card w-full max-w-sm rounded-2xl p-6 text-center">
        <div class="mx-auto h-12 w-12 rounded-full bg-[#FDF0D5] text-[#8A5A00] flex items-center justify-center mb-4">
            <i class="fas fa-exclamation-triangle"></i>
        </div>
        <h2 id="form-dialog-title" class="font-display text-lg font-bold text-[#1C1B19] dark:text-[#F5F1E8]">
            Check your details
        </h2>
        <p id="form-dialog-message" class="mt-2 text-sm text-[#6B6459] dark:text-[#B7AE9F] leading-relaxed"></p>
        <button type="button" id="form-dialog-ok" class="mt-5 w-full btn-gold-cta py-2.5 px-4 text-sm font-semibold">
            OK
        </button>
    </div>
</div>

<script>
    function togglePassword(inputId) {
        var input = document.getElementById(inputId);
        var icon = input.nextElementSibling.querySelector('i');
        if (input.type === 'password') {
            input.type = 'text';
            icon.classList.replace('fa-eye', 'fa-eye-slash');
        } else {
            input.type = 'password';
            icon.classList.replace('fa-eye-slash', 'fa-eye');
        }
    }

    (function () {
        var dialog = document.getElementById('form-dialog');
        var message = document.getElementById('form-dialog-message');
        var okButton = document.getElementById('form-dialog-ok');
        var returnField = null;

        function showDialog(text, field) {
            message.textContent = text;
            returnField = field || null;
            dialog.classList.remove('hidden');
            dialog.classList.add('flex');
            okButton.focus();
        }

        function closeDialog() {
            dialog.classList.add('hidden');
            dialog.classList.remove('flex');
            if (returnField) {
                returnField.focus();
                if (returnField.select) returnField.select();
            }
        }

        okButton.addEventListener('click', closeDialog);
        dialog.addEventListener('click', function (e) {
            if (e.target === dialog) closeDialog();
        });
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape' && !dialog.classList.contains('hidden')) closeDialog();
        });

        document.querySelector('form').addEventListener('submit', function (e) {
            var passwordField = document.getElementById('password');
            var password = passwordField.value;
            var passwordLength = password.length;
            var confirmPassword = document.getElementById('confirmPassword').value;
            var terms = document.getElementById('terms');

            if (passwordLength > 0 && passwordLength < 6) {
                e.preventDefault();
                showDialog('Use at least 6 characters for the password.', passwordField);
                return;
            }
            if (password !== confirmPassword) {
                e.preventDefault();
                showDialog('The two passwords do not match.', document.getElementById('confirmPassword'));
                return;
            }
            if (!terms.checked) {
                e.preventDefault();
                showDialog('Accept the terms to continue.', terms);
            }
        });
    })();
</script>

<jsp:include page="../fragments/footer.jsp"/>
