<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="../fragments/header.jsp">
    <jsp:param name="pageTitle" value="Users - EduFix Support Desk"/>
</jsp:include>

<jsp:include page="../fragments/navigation.jsp"/>

<main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-1 w-full">
    <div class="mb-8">
        <h1 class="text-3xl font-bold text-gray-900">Users</h1>
        <p class="text-gray-600">Change a role or reset a password</p>
    </div>

    <div class="bg-white rounded-lg shadow overflow-hidden">
        <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Name</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Username</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Email</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Active</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Role</th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Actions</th>
                </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                <c:forEach items="${users}" var="user">
                    <tr class="hover:bg-gray-50">
                        <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">
                            ${user.firstName} ${user.lastName}
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">${user.username}</td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            ${user.email}
                            <c:if test="${user.emailVerificationStatus != 'VERIFIED'}">
                                <span class="ml-1 px-2 py-0.5 text-xs font-medium bg-[#FDF0D5] text-[#8A5A00] dark:bg-[#33280F] dark:text-[#F6C86A] rounded-full">Unverified</span>
                            </c:if>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                            <c:choose>
                                <c:when test="${user.enabled}">
                                    <span class="px-2 py-1 text-xs font-medium bg-[#EAF6EF] text-[#1F5C39] dark:bg-[#16301F] dark:text-[#A8E0BF] rounded-full">Yes</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="px-2 py-1 text-xs font-medium bg-[#FBEAE8] text-[#B3261E] dark:bg-[#3A1D1A] dark:text-[#FF9A90] rounded-full">No</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap">
                            <form action="${pageContext.request.contextPath}/admin/users/${user.id}/update-role" method="post"
                                  class="flex items-center space-x-2">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                <select id="role-${user.id}" name="role"
                                        class="border border-gray-300 rounded-xl px-2 py-1 text-sm min-w-[12rem] focus:outline-none focus:ring-2 focus:ring-primary">
                                    <c:forEach items="${roles}" var="role">
                                        <option value="${role}" ${role == user.role ? 'selected' : ''}>${role.label}</option>
                                    </c:forEach>
                                </select>
                                <button type="submit"
                                        class="inline-flex justify-center py-1 px-3 border border-transparent shadow-sm text-sm font-medium rounded-xl btn-gold-cta">
                                    Save
                                </button>
                            </form>
                        </td>
                        <td class="px-6 py-4 whitespace-nowrap">
                            <div class="flex items-center space-x-2">
                                <c:if test="${user.emailVerificationStatus != 'VERIFIED'}">
                                    <form action="${pageContext.request.contextPath}/admin/users/${user.id}/verify-email" method="post">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                        <button type="submit"
                                                class="inline-flex items-center py-1 px-3 border border-gray-300 shadow-sm text-sm font-medium rounded-xl text-gray-700 bg-white hover:bg-gray-50">
                                            <i class="fas fa-envelope-circle-check mr-1"></i> Verify
                                        </button>
                                    </form>
                                </c:if>
                                <form action="${pageContext.request.contextPath}/admin/users/${user.id}/reset-password" method="post"
                                      onsubmit="return confirm('Reset the password for this user?');">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    <button type="submit"
                                            class="inline-flex items-center py-1 px-3 border border-gray-300 shadow-sm text-sm font-medium rounded-xl text-gray-700 bg-white hover:bg-gray-50">
                                        <i class="fas fa-key mr-1"></i> Reset
                                    </button>
                                </form>
                                <c:if test="${user.id != currentUser.id}">
                                    <form action="${pageContext.request.contextPath}/admin/users/${user.id}/delete" method="post"
                                          onsubmit="return confirm('Delete this user? This cannot be undone.');">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                        <button type="submit"
                                                class="inline-flex items-center py-1 px-3 border border-transparent shadow-sm text-sm font-medium rounded-xl text-white bg-red-600 hover:bg-red-700">
                                            <i class="fas fa-trash mr-1"></i> Delete
                                        </button>
                                    </form>
                                </c:if>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>

        <c:if test="${empty users}">
            <div class="text-center py-12 text-gray-500">No users yet.</div>
        </c:if>
    </div>
</main>

<jsp:include page="../fragments/footer.jsp"/>
