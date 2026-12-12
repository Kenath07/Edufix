<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Sign in - EduFix"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="flex-1 flex items-center justify-center py-12 px-4 sm:px-6 lg:px-8">
    <div class="max-w-4xl w-full surface-card rounded-2xl overflow-hidden">
        <div class="grid grid-cols-1 lg:grid-cols-2">

            <!-- Illustration panel -->
            <div class="hidden lg:flex flex-col justify-center items-center bg-[#F4EFE6] dark:bg-[#26221C] p-8 border-r border-[#E6DFD3] dark:border-[#332E26]">
                <img src="${pageContext.request.contextPath}/images/login-illustration.jpg"
                     alt="A student waving, with a laptop and a stack of books"
                     width="330" height="444"
                     class="w-full max-w-[290px] rounded-xl border border-[#E6DFD3] dark:border-[#453E33]">
                <p class="mt-5 text-sm text-[#6B6459] dark:text-[#B7AE9F] text-center max-w-[260px]">
                    Your account and your tickets stay private.
                </p>
            </div>

            <!-- Form -->
            <div class="p-8 sm:p-10">
                <p class="eyebrow mb-3">Welcome back</p>
                <h1 class="font-display text-3xl font-extrabold text-[#1C1B19] dark:text-[#F5F1E8]">Sign in</h1>
                <p class="mt-2 text-sm text-[#6B6459] dark:text-[#B7AE9F]">
                    Use your EduFix username and password.
                </p>

                <c:if test="${not empty error}">
                    <div class="mt-5 bg-[#FBEAE8] dark:bg-[#3A1D1A] border-l-4 border-[#B3261E] p-4 rounded-md" role="alert">
                        <div class="flex items-center">
                            <i class="fas fa-exclamation-circle text-[#B3261E] dark:text-[#FF9A90] mr-2.5"></i>
                            <p class="text-sm text-[#8C1D18] dark:text-[#FFB4AB]">${error}</p>
                        </div>
                    </div>
                </c:if>

                <c:if test="${not empty message}">
                    <div class="mt-5 bg-[#EAF6EF] dark:bg-[#16301F] border-l-4 border-[#2E7D4F] p-4 rounded-md" role="alert">
                        <div class="flex items-center">
                            <i class="fas fa-check-circle text-[#2E7D4F] dark:text-[#7FD1A0] mr-2.5"></i>
                            <p class="text-sm text-[#1F5C39] dark:text-[#A8E0BF]">${message}</p>
                        </div>
                    </div>
                </c:if>

                <form class="mt-6 space-y-5" action="${pageContext.request.contextPath}/login" method="POST" novalidate>
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

                    <div>
                        <label for="username">Username</label>
                        <div class="relative">
                            <div class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none">
                                <i class="fas fa-user text-[#948C7E]"></i>
                            </div>
                            <input id="username" name="username" type="text" autocomplete="username" required
                                   class="pl-10 pr-10" placeholder="Your username"
                                   aria-describedby="username-note" aria-invalid="false">
                            <span id="username-status" class="field-status" aria-hidden="true">
                                <i class="fas fa-check"></i>
                            </span>
                        </div>
                        <p id="username-note" class="field-note" role="status" aria-live="polite"></p>
                    </div>

                    <div>
                        <label for="password">Password</label>
                        <div class="relative">
                            <div class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none">
                                <i class="fas fa-lock text-[#948C7E]"></i>
                            </div>
                            <input id="password" name="password" type="password" autocomplete="current-password" required
                                   class="pl-10 pr-10" placeholder="Your password"
                                   aria-describedby="password-note" aria-invalid="false">
                            <span id="password-status" class="field-status" aria-hidden="true">
                                <i class="fas fa-check"></i>
                            </span>
                        </div>
                        <p id="password-note" class="field-note" role="status" aria-live="polite"></p>
                    </div>

                    <label class="flex items-center text-sm text-[#6B6459] dark:text-[#B7AE9F] cursor-pointer">
                        <input id="remember-me" name="remember-me" type="checkbox"
                               class="h-4 w-4 text-[#F6A81C] focus:ring-[#F6A81C] border-[#D6CCBC] rounded mr-2">
                        <span>Keep me signed in</span>
                    </label>

                    <button type="submit"
                            class="w-full btn-gold-cta py-3 px-4 text-sm font-semibold flex items-center justify-center">
                        <i class="fas fa-sign-in-alt mr-2"></i>
                        <span>Sign in</span>
                    </button>

                    <p class="text-center text-sm text-[#6B6459] dark:text-[#B7AE9F]">
                        No account yet?
                        <a href="${pageContext.request.contextPath}/register" class="font-semibold text-[#2F5BFF] dark:text-[#7C97FF] hover:underline ml-1">
                            Create one for free
                        </a>
                    </p>
                </form>
            </div>
        </div>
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

        var form = document.querySelector('form');
        var usernameField = document.getElementById('username');
        var passwordField = document.getElementById('password');
        var usernameNote = document.getElementById('username-note');
        var passwordNote = document.getElementById('password-note');
        var usernameStatus = document.getElementById('username-status');
        var passwordStatus = document.getElementById('password-status');
        var submitButton = form.querySelector('button[type="submit"]');
        var contextPath = '${pageContext.request.contextPath}';

        // state: '', 'valid', 'warn' or 'invalid'
        function setFieldState(field, note, statusIcon, state, text) {
            field.classList.remove('field-valid', 'field-warn', 'field-invalid');
            note.className = 'field-note';
            note.textContent = text || '';
            statusIcon.classList.remove('is-visible');
            if (state === 'valid') {
                field.classList.add('field-valid');
                statusIcon.classList.add('is-visible');
                note.classList.add('is-valid');
            } else if (state === 'warn') {
                field.classList.add('field-warn');
                note.classList.add('is-warn');
            } else if (state === 'invalid') {
                field.classList.add('field-invalid');
                note.classList.add('is-invalid');
            }
            field.setAttribute('aria-invalid', state === 'invalid' ? 'true' : 'false');
        }

        // Username: ask the server only when the user stops typing
        var usernameTimer = null;
        var usernameRequest = 0;

        function clearUsernameState() {
            setFieldState(usernameField, usernameNote, usernameStatus, '', '');
        }

        function checkUsername() {
            var value = usernameField.value.trim();
            if (!value) {
                clearUsernameState();
                return;
            }
            var requestId = ++usernameRequest;
            fetch(contextPath + '/api/username-check?username=' + encodeURIComponent(value), {
                headers: {'Accept': 'application/json'},
                credentials: 'same-origin'
            }).then(function (response) {
                return response.json();
            }).then(function (data) {
                if (requestId !== usernameRequest) return;
                if (data.status === 'FOUND') {
                    setFieldState(usernameField, usernameNote, usernameStatus, 'valid', 'Username found. Enter your password.');
                } else if (data.status === 'NOT_FOUND') {
                    setFieldState(usernameField, usernameNote, usernameStatus, 'warn', 'No account has this username.');
                } else if (data.status === 'INVALID') {
                    setFieldState(usernameField, usernameNote, usernameStatus, 'invalid', 'Use 3 to 30 letters, numbers, dots, dashes or underscores.');
                }
            }).catch(function () {
                // Network problem: leave the field as it is and let the form submit.
            });
        }

        usernameField.addEventListener('input', function () {
            clearTimeout(usernameTimer);
            if (usernameField.classList.contains('field-invalid')) {
                clearUsernameState();
            }
            usernameTimer = setTimeout(checkUsername, 500);
        });

        usernameField.addEventListener('blur', function () {
            clearTimeout(usernameTimer);
            checkUsername();
        });

        passwordField.addEventListener('input', function () {
            clearTimeout(usernameTimer);
            if (passwordField.classList.contains('field-invalid') || passwordField.classList.contains('field-valid')) {
                setFieldState(passwordField, passwordNote, passwordStatus, '', '');
            }
        });

        form.addEventListener('submit', function (e) {
            e.preventDefault();
            clearTimeout(usernameTimer);

            if (!usernameField.value.trim()) {
                showDialog('Enter your username.', usernameField);
                return;
            }
            if (!passwordField.value.trim()) {
                showDialog('Enter your password.', passwordField);
                return;
            }

            var token = form.querySelector('input[name="_csrf"]');
            var remember = form.querySelector('input[name="remember-me"]');
            var body = new URLSearchParams();
            body.append('username', usernameField.value);
            body.append('password', passwordField.value);
            if (remember && remember.checked) body.append('remember-me', remember.value || 'on');
            if (token) body.append(token.name, token.value);

            submitButton.disabled = true;

            // Spring Security checks the real password. The reply is a redirect:
            // /dashboard on success, /login?error when the details are wrong.
            fetch(contextPath + '/login', {
                method: 'POST',
                credentials: 'same-origin',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: body.toString()
            }).then(function (response) {
                if (response.url && response.url.indexOf('/dashboard') !== -1) {
                    setFieldState(usernameField, usernameNote, usernameStatus, 'valid', 'Username found.');
                    setFieldState(passwordField, passwordNote, passwordStatus, 'valid', 'Password correct. Signing you in...');
                    window.setTimeout(function () {
                        window.location.href = contextPath + '/dashboard';
                    }, 900);
                } else {
                    setFieldState(usernameField, usernameNote, usernameStatus, 'invalid', 'Username or password is not correct.');
                    setFieldState(passwordField, passwordNote, passwordStatus, 'invalid', 'Check your password and try again.');
                    submitButton.disabled = false;
                    passwordField.focus();
                    if (passwordField.select) passwordField.select();
                }
            }).catch(function () {
                submitButton.disabled = false;
                form.submit();
            });
        });
    })();
</script>

<jsp:include page="../fragments/footer.jsp"/>
