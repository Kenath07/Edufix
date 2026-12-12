<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${not empty param.pageTitle ? param.pageTitle : (pageTitle != null ? pageTitle : 'EduFix Support Desk')}" /></title>
    <script>
        (function () {
            try {
                if (localStorage.getItem('edufix-theme') === 'dark') {
                    document.documentElement.classList.add('dark');
                }
            } catch (e) {}
        })();
    </script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@600;700;800;900&family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            darkMode: 'class',
            theme: {
                extend: {
                    colors: {
                        primary: '#2F5BFF',
                        secondary: '#F6A81C',
                        accent: '#F26522',
                        dark: '#14120F',
                        light: '#FAF7F1',
                        ink: '#1C1B19',
                        paper: '#FAF7F1'
                    },
                    fontFamily: {
                        sans: ['Poppins', 'system-ui', 'sans-serif'],
                        display: ['Montserrat', 'Poppins', 'system-ui', 'sans-serif']
                    }
                }
            }
        }
    </script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/images/logo.svg">
    <link rel="apple-touch-icon" href="${pageContext.request.contextPath}/images/mascot-boy.png">
    <meta name="theme-color" content="#FAF7F1">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css?v=11">
</head>
<body class="edufix-canvas min-h-screen flex flex-col antialiased">
<!-- Notification messages -->
<c:if test="${not empty message}">
    <div class="fixed top-20 right-4 z-50 bg-white dark:bg-[#1D1A16] border border-[#1C1B19] dark:border-[#F5F1E8] text-[#1C1B19] dark:text-[#F5F1E8] px-4 py-3 rounded-lg shadow-md" id="successMessage">
        <div class="flex items-center">
            <i class="fas fa-check-circle mr-2 text-[#D98A05]"></i>
            <span class="text-sm font-medium">${message}</span>
            <button type="button" class="ml-4 opacity-60 hover:opacity-100" onclick="closeNotification('successMessage')">
                <i class="fas fa-times"></i>
            </button>
        </div>
    </div>
</c:if>

<c:if test="${not empty error}">
    <div class="fixed top-20 right-4 z-50 bg-white dark:bg-[#1D1A16] border border-[#B3261E] text-[#B3261E] dark:text-[#FF9A90] px-4 py-3 rounded-lg shadow-md" id="errorMessage">
        <div class="flex items-center">
            <i class="fas fa-exclamation-circle mr-2"></i>
            <span class="text-sm font-medium">${error}</span>
            <button type="button" class="ml-4 opacity-60 hover:opacity-100" onclick="closeNotification('errorMessage')">
                <i class="fas fa-times"></i>
            </button>
        </div>
    </div>
</c:if>
