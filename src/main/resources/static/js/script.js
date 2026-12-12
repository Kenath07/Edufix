// script.js - EduFix Helpdesk System Frontend JavaScript

document.addEventListener('DOMContentLoaded', function() {
    // Initialize the application
    initApplication();

    // Set up event listeners
    setupEventListeners();

    // Load initial data if needed
    loadInitialData();
});

// Application state
const appState = {
    currentUser: null,
    tickets: [],
    currentTicket: null,
    supportStaff: [],
    responseTemplates: [],
    isEditing: false
};

// API endpoints configuration
const API_ENDPOINTS = {
    TICKETS: '/api/tickets',
    USERS: '/api/users',
    AUTH: '/api/auth',
    SUPPORT_STAFF: '/api/users/support-staff',
    RESPONSE_TEMPLATES: '/api/templates',
    UPLOADS: '/api/uploads'
};

// Initialize the application
function initApplication() {
    console.log('EduFix Helpdesk System Initialized');

    // Check if user is authenticated
    checkAuthentication();

    // Initialize tooltips and other UI components
    initUIComponents();
}

// Set up event listeners
function setupEventListeners() {
    // Ticket form submission
    const ticketForm = document.getElementById('ticket-form');
    if (ticketForm) {
        ticketForm.addEventListener('submit', handleTicketSubmit);
    }

    // Ticket search functionality
    const searchInput = document.getElementById('ticket-search');
    if (searchInput) {
        searchInput.addEventListener('input', handleTicketSearch);
    }

    // Status filter
    const statusFilter = document.getElementById('status-filter');
    if (statusFilter) {
        statusFilter.addEventListener('change', filterTickets);
    }

    // Category filter
    const categoryFilter = document.getElementById('category-filter');
    if (categoryFilter) {
        categoryFilter.addEventListener('change', filterTickets);
    }

    // Priority filter
    const priorityFilter = document.getElementById('priority-filter');
    if (priorityFilter) {
        priorityFilter.addEventListener('change', filterTickets);
    }

    // Reply form submission
    const replyForm = document.getElementById('reply-form');
    if (replyForm) {
        replyForm.addEventListener('submit', handleReplySubmit);
    }

    // File upload handling
    const fileInput = document.getElementById('file-upload');
    if (fileInput) {
        fileInput.addEventListener('change', handleFileUpload);
    }

    // Template selection
    const templateSelect = document.getElementById('response-templates');
    if (templateSelect) {
        templateSelect.addEventListener('change', handleTemplateSelect);
    }

    // Modal functionality
    setupModalListeners();

    // Real-time updates (polling as fallback for WebSockets)
    startPollingForUpdates();
}

// Load initial data
function loadInitialData() {
    // Load user profile
    loadUserProfile();

    // Load tickets based on user role
    loadTickets();

    // Load support staff for assignment (if user has permission)
    if (userHasRole(['SUPPORT_STAFF', 'ADMINISTRATIVE_STAFF', 'SYSTEM_ADMINISTRATOR'])) {
        loadSupportStaff();
    }

    // Load response templates (if user has permission)
    if (userHasRole(['SUPPORT_STAFF', 'ADMINISTRATIVE_STAFF'])) {
        loadResponseTemplates();
    }
}

// Check user authentication
function checkAuthentication() {
    // In a real implementation, you would verify the user's session or JWT token
    // For now, we'll check if we have user data in localStorage
    const userData = localStorage.getItem('currentUser');
    if (userData) {
        appState.currentUser = JSON.parse(userData);
        updateUIForUserRole(appState.currentUser.role);
    } else {
        // Redirect to login if not authenticated
        window.location.href = '/login';
    }
}

// Load user profile
function loadUserProfile() {
    fetch('/api/user/profile', {
        method: 'GET',
        headers: {
            'Content-Type': 'application/json',
            'X-CSRF-TOKEN': getCSRFToken()
        },
        credentials: 'include'
    })
        .then(response => {
            if (!response.ok) {
                throw new Error('Failed to fetch user profile');
            }
            return response.json();
        })
        .then(user => {
            appState.currentUser = user;
            localStorage.setItem('currentUser', JSON.stringify(user));
            updateUIForUserRole(user.role);
        })
        .catch(error => {
            console.error('Error loading user profile:', error);
            showNotification('Error loading user profile', 'error');
        });
}

// Load tickets based on user role
function loadTickets() {
    let url = '/api/tickets';

    // Adjust endpoint based on user role
    if (appState.currentUser.role === 'STUDENT') {
        url = '/api/tickets/my-tickets';
    } else if (['SUPPORT_STAFF', 'ADMINISTRATIVE_STAFF'].includes(appState.currentUser.role)) {
        url = '/api/tickets/assigned';
    }

    fetch(url, {
        method: 'GET',
        headers: {
            'Content-Type': 'application/json',
            'X-CSRF-TOKEN': getCSRFToken()
        },
        credentials: 'include'
    })
        .then(response => {
            if (!response.ok) {
                throw new Error('Failed to fetch tickets');
            }
            return response.json();
        })
        .then(tickets => {
            appState.tickets = tickets;
            displayTickets(tickets);
            updateTicketCounts(tickets);
        })
        .catch(error => {
            console.error('Error loading tickets:', error);
            showNotification('Error loading tickets', 'error');
        });
}

// Display tickets in the UI
function displayTickets(tickets) {
    const ticketsContainer = document.getElementById('tickets-container');
    const ticketsTable = document.getElementById('tickets-table');

    if (!ticketsContainer && !ticketsTable) return;

    if (tickets.length === 0) {
        const emptyMessage = `
            <div class="bg-white rounded-lg shadow-md p-6 text-center">
                <i class="fas fa-ticket-alt text-4xl text-gray-300 mb-4"></i>
                <h3 class="text-lg font-medium text-gray-700">No tickets found</h3>
                <p class="text-gray-500 mt-2">You haven't created any tickets yet.</p>
                <a href="/tickets/create" class="mt-4 inline-block bg-primary hover:bg-blue-700 text-white px-4 py-2 rounded">
                    Create your first ticket
                </a>
            </div>
        `;

        if (ticketsContainer) {
            ticketsContainer.innerHTML = emptyMessage;
        }
        return;
    }

    // Create table rows for tickets
    let ticketsHTML = '';

    tickets.forEach(ticket => {
        const statusClass = getStatusClass(ticket.status);
        const priorityClass = getPriorityClass(ticket.priority);
        const createdAt = new Date(ticket.createdAt).toLocaleDateString();

        ticketsHTML += `
            <tr class="border-b border-gray-200 hover:bg-gray-50">
                <td class="px-6 py-4 whitespace-nowrap">
                    <div class="text-sm font-medium text-gray-900">${ticket.id}</div>
                </td>
                <td class="px-6 py-4 whitespace-nowrap">
                    <div class="text-sm font-medium text-primary">
                        <a href="/tickets/${ticket.id}" class="hover:underline">${ticket.title}</a>
                    </div>
                </td>
                <td class="px-6 py-4 whitespace-nowrap">
                    <span class="px-2 py-1 text-xs font-medium rounded-full ${getCategoryClass(ticket.category)}">
                        ${ticket.category}
                    </span>
                </td>
                <td class="px-6 py-4 whitespace-nowrap">
                    <span class="px-2 py-1 text-xs font-medium rounded-full ${statusClass}">
                        ${ticket.status}
                    </span>
                </td>
                <td class="px-6 py-4 whitespace-nowrap">
                    <span class="px-2 py-1 text-xs font-medium rounded-full ${priorityClass}">
                        ${ticket.priority}
                    </span>
                </td>
                <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                    ${createdAt}
                </td>
                <td class="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                    <a href="/tickets/${ticket.id}" class="text-primary hover:text-blue-900 mr-3">
                        <i class="fas fa-eye"></i> View
                    </a>
                    ${ticket.status === 'OPEN' ? `
                    <a href="/tickets/${ticket.id}/edit" class="text-yellow-600 hover:text-yellow-900">
                        <i class="fas fa-edit"></i> Edit
                    </a>
                    ` : ''}
                </td>
            </tr>
        `;
    });

    if (ticketsTable) {
        const tbody = ticketsTable.querySelector('tbody');
        if (tbody) {
            tbody.innerHTML = ticketsHTML;
        }
    }
}

// Handle ticket form submission
function handleTicketSubmit(event) {
    event.preventDefault();

    const form = event.target;
    const formData = new FormData(form);
    const submitButton = form.querySelector('button[type="submit"]');
    const originalButtonText = submitButton.textContent;

    // Show loading state
    submitButton.disabled = true;
    submitButton.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Creating...';

    // Convert FormData to JSON
    const jsonData = {};
    formData.forEach((value, key) => {
        jsonData[key] = value;
    });

    fetch(form.action, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            'X-CSRF-TOKEN': getCSRFToken()
        },
        body: JSON.stringify(jsonData),
        credentials: 'include'
    })
        .then(response => {
            if (!response.ok) {
                return response.json().then(err => { throw new Error(err.message || 'Failed to create ticket') });
            }
            return response.json();
        })
        .then(ticket => {
            showNotification('Ticket created successfully!', 'success');
            form.reset();

            // Redirect to the new ticket or refresh the list
            setTimeout(() => {
                window.location.href = `/tickets/${ticket.id}`;
            }, 1500);
        })
        .catch(error => {
            console.error('Error creating ticket:', error);
            showNotification(error.message || 'Error creating ticket', 'error');
        })
        .finally(() => {
            // Restore button state
            submitButton.disabled = false;
            submitButton.textContent = originalButtonText;
        });
}

// Handle reply form submission
function handleReplySubmit(event) {
    event.preventDefault();

    const form = event.target;
    const formData = new FormData(form);
    const ticketId = form.dataset.ticketId;
    const submitButton = form.querySelector('button[type="submit"]');
    const originalButtonText = submitButton.textContent;

    // Show loading state
    submitButton.disabled = true;
    submitButton.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Posting...';

    fetch(`/api/tickets/${ticketId}/replies`, {
        method: 'POST',
        headers: {
            'X-CSRF-TOKEN': getCSRFToken()
        },
        body: formData,
        credentials: 'include'
    })
        .then(response => {
            if (!response.ok) {
                return response.json().then(err => { throw new Error(err.message || 'Failed to post reply') });
            }
            return response.json();
        })
        .then(reply => {
            showNotification('Reply posted successfully!', 'success');
            form.reset();

            // Add the new reply to the UI
            addReplyToUI(reply);

            // Refresh the ticket to get updated status if needed
            loadTicketDetails(ticketId);
        })
        .catch(error => {
            console.error('Error posting reply:', error);
            showNotification(error.message || 'Error posting reply', 'error');
        })
        .finally(() => {
            // Restore button state
            submitButton.disabled = false;
            submitButton.textContent = originalButtonText;
        });
}

// Handle file upload
function handleFileUpload(event) {
    const file = event.target.files[0];
    if (!file) return;

    // Validate file size (max 10MB)
    const maxSize = 10 * 1024 * 1024; // 10MB
    if (file.size > maxSize) {
        showNotification('File size must be less than 10MB', 'error');
        event.target.value = '';
        return;
    }

    // Validate file type
    const allowedTypes = ['image/jpeg', 'image/png', 'image/gif', 'application/pdf',
        'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'text/plain'];
    if (!allowedTypes.includes(file.type)) {
        showNotification('Invalid file type. Please upload images, PDFs, or documents', 'error');
        event.target.value = '';
        return;
    }

    // Show preview for images
    if (file.type.startsWith('image/')) {
        const reader = new FileReader();
        reader.onload = function(e) {
            const preview = document.getElementById('file-preview');
            if (preview) {
                preview.innerHTML = `
                    <img src="${e.target.result}" alt="File preview" class="max-w-full h-auto max-h-32 rounded">
                    <button type="button" onclick="clearFilePreview()" class="mt-2 text-red-600 text-sm">
                        <i class="fas fa-times"></i> Remove
                    </button>
                `;
            }
        };
        reader.readAsDataURL(file);
    }
}

// Handle ticket search
function handleTicketSearch(event) {
    const searchTerm = event.target.value.toLowerCase();
    const filteredTickets = appState.tickets.filter(ticket => {
        return ticket.title.toLowerCase().includes(searchTerm) ||
            ticket.description.toLowerCase().includes(searchTerm) ||
            ticket.id.toString().includes(searchTerm);
    });

    displayTickets(filteredTickets);
}

// Filter tickets based on multiple criteria
function filterTickets() {
    const statusFilter = document.getElementById('status-filter');
    const categoryFilter = document.getElementById('category-filter');
    const priorityFilter = document.getElementById('priority-filter');

    const statusValue = statusFilter ? statusFilter.value : 'all';
    const categoryValue = categoryFilter ? categoryFilter.value : 'all';
    const priorityValue = priorityFilter ? priorityFilter.value : 'all';

    const filteredTickets = appState.tickets.filter(ticket => {
        let statusMatch = statusValue === 'all' || ticket.status === statusValue;
        let categoryMatch = categoryValue === 'all' || ticket.category === categoryValue;
        let priorityMatch = priorityValue === 'all' || ticket.priority === priorityValue;

        return statusMatch && categoryMatch && priorityMatch;
    });

    displayTickets(filteredTickets);
}

// Update ticket counts in the dashboard
function updateTicketCounts(tickets) {
    if (!document.getElementById('dashboard-counts')) return;

    const counts = {
        open: tickets.filter(t => t.status === 'OPEN').length,
        inProgress: tickets.filter(t => t.status === 'IN_PROGRESS').length,
        resolved: tickets.filter(t => t.status === 'RESOLVED').length,
        closed: tickets.filter(t => t.status === 'CLOSED').length,
        total: tickets.length
    };

    // Update counts in the UI
    Object.keys(counts).forEach(key => {
        const element = document.getElementById(`count-${key}`);
        if (element) {
            element.textContent = counts[key];
        }
    });
}

// Load support staff for ticket assignment
function loadSupportStaff() {
    fetch('/api/users/support-staff', {
        method: 'GET',
        headers: {
            'Content-Type': 'application/json',
            'X-CSRF-TOKEN': getCSRFToken()
        },
        credentials: 'include'
    })
        .then(response => {
            if (!response.ok) {
                throw new Error('Failed to fetch support staff');
            }
            return response.json();
        })
        .then(staff => {
            appState.supportStaff = staff;
            populateSupportStaffDropdown(staff);
        })
        .catch(error => {
            console.error('Error loading support staff:', error);
        });
}

// Load response templates
function loadResponseTemplates() {
    fetch('/api/templates', {
        method: 'GET',
        headers: {
            'Content-Type': 'application/json',
            'X-CSRF-TOKEN': getCSRFToken()
        },
        credentials: 'include'
    })
        .then(response => {
            if (!response.ok) {
                throw new Error('Failed to fetch response templates');
            }
            return response.json();
        })
        .then(templates => {
            appState.responseTemplates = templates;
            populateTemplatesDropdown(templates);
        })
        .catch(error => {
            console.error('Error loading response templates:', error);
        });
}

// Handle template selection
function handleTemplateSelect(event) {
    const templateId = event.target.value;
    if (!templateId) return;

    const template = appState.responseTemplates.find(t => t.id == templateId);
    if (template) {
        const replyTextarea = document.getElementById('reply-message');
        if (replyTextarea) {
            replyTextarea.value = template.content;
        }
    }

    // Reset selection
    event.target.value = '';
}

// Update UI based on user role
function updateUIForUserRole(role) {
    // Show/hide elements based on role
    const adminElements = document.querySelectorAll('.admin-only');
    const supportElements = document.querySelectorAll('.support-only');
    const studentElements = document.querySelectorAll('.student-only');
    const managementElements = document.querySelectorAll('.management-only');

    adminElements.forEach(el => {
        el.style.display = (role === 'ADMINISTRATIVE_STAFF' || role === 'SYSTEM_ADMINISTRATOR') ? '' : 'none';
    });

    supportElements.forEach(el => {
        el.style.display = (role === 'SUPPORT_STAFF' || role === 'ADMINISTRATIVE_STAFF' || role === 'SYSTEM_ADMINISTRATOR') ? '' : 'none';
    });

    studentElements.forEach(el => {
        el.style.display = role === 'STUDENT' ? '' : 'none';
    });

    managementElements.forEach(el => {
        el.style.display = role === 'MANAGEMENT' ? '' : 'none';
    });

    // Update user name in navbar
    const userNameElement = document.getElementById('user-name');
    if (userNameElement && appState.currentUser) {
        userNameElement.textContent = appState.currentUser.firstName + ' ' + appState.currentUser.lastName;
    }
}

// Check if user has specific role(s)
function userHasRole(roles) {
    if (!appState.currentUser) return false;
    return roles.includes(appState.currentUser.role);
}

// Get CSRF token from meta tag
function getCSRFToken() {
    const metaTag = document.querySelector('meta[name="_csrf"]');
    return metaTag ? metaTag.content : '';
}

// Show notification
function showNotification(message, type = 'info') {
    // Remove existing notifications
    removeExistingNotifications();

    const notification = document.createElement('div');
    notification.className = `fixed top-4 right-4 z-50 px-4 py-3 rounded shadow-lg text-white ${getNotificationClass(type)}`;
    notification.innerHTML = `
        <div class="flex items-center">
            <i class="${getNotificationIcon(type)} mr-2"></i>
            <span>${message}</span>
            <button onclick="this.parentElement.parentElement.remove()" class="ml-4">
                <i class="fas fa-times"></i>
            </button>
        </div>
    `;

    document.body.appendChild(notification);

    // Auto remove after 5 seconds
    setTimeout(() => {
        if (notification.parentElement) {
            notification.remove();
        }
    }, 5000);
}

// Remove existing notifications
function removeExistingNotifications() {
    const existingNotifications = document.querySelectorAll('.fixed.top-4.right-4.z-50');
    existingNotifications.forEach(notification => {
        notification.remove();
    });
}

// Get notification class based on type
function getNotificationClass(type) {
    switch (type) {
        case 'success': return 'bg-green-500';
        case 'error': return 'bg-red-500';
        case 'warning': return 'bg-yellow-500';
        default: return 'bg-blue-500';
    }
}

// Get notification icon based on type
function getNotificationIcon(type) {
    switch (type) {
        case 'success': return 'fas fa-check-circle';
        case 'error': return 'fas fa-exclamation-circle';
        case 'warning': return 'fas fa-exclamation-triangle';
        default: return 'fas fa-info-circle';
    }
}

// Get status class for styling
function getStatusClass(status) {
    switch (status) {
        case 'OPEN': return 'bg-yellow-100 text-yellow-800';
        case 'IN_PROGRESS': return 'bg-blue-100 text-blue-800';
        case 'RESOLVED': return 'bg-green-100 text-green-800';
        case 'CLOSED': return 'bg-gray-100 text-gray-800';
        default: return 'bg-gray-100 text-gray-800';
    }
}

// Get priority class for styling
function getPriorityClass(priority) {
    switch (priority) {
        case 'HIGH': return 'bg-red-100 text-red-800';
        case 'MEDIUM': return 'bg-yellow-100 text-yellow-800';
        case 'LOW': return 'bg-green-100 text-green-800';
        default: return 'bg-gray-100 text-gray-800';
    }
}

// Get category class for styling
function getCategoryClass(category) {
    switch (category) {
        case 'ACADEMIC': return 'bg-purple-100 text-purple-800';
        case 'ADMINISTRATIVE': return 'bg-indigo-100 text-indigo-800';
        case 'TECHNICAL': return 'bg-blue-100 text-blue-800';
        case 'FINANCIAL': return 'bg-green-100 text-green-800';
        case 'FACILITY': return 'bg-yellow-100 text-yellow-800';
        case 'OTHER': return 'bg-gray-100 text-gray-800';
        default: return 'bg-gray-100 text-gray-800';
    }
}

// Initialize UI components
function initUIComponents() {
    // Initialize tooltips
    const tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
    tooltipTriggerList.map(function (tooltipTriggerEl) {
        return new bootstrap.Tooltip(tooltipTriggerEl);
    });

    // Initialize charts if Chart.js is available
    if (typeof Chart !== 'undefined') {
        initCharts();
    }
}

// Setup modal listeners
function setupModalListeners() {
    // Close modals on escape key
    document.addEventListener('keydown', function(event) {
        if (event.key === 'Escape') {
            const modals = document.querySelectorAll('.modal');
            modals.forEach(modal => {
                const modalInstance = bootstrap.Modal.getInstance(modal);
                if (modalInstance) {
                    modalInstance.hide();
                }
            });
        }
    });
}

// Start polling for updates (fallback for WebSockets)
function startPollingForUpdates() {
    // Only poll if on a page that needs real-time updates
    if (!document.getElementById('tickets-container') &&
        !document.getElementById('ticket-details')) {
        return;
    }

    setInterval(() => {
        loadTickets();
    }, 30000); // Poll every 30 seconds
}

// Initialize charts for analytics dashboard
function initCharts() {
    const analyticsCanvas = document.getElementById('analytics-chart');
    if (!analyticsCanvas) return;

    const ctx = analyticsCanvas.getContext('2d');

    // Example chart data - in a real app, you would fetch this from the API
    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: ['January', 'February', 'March', 'April', 'May', 'June'],
            datasets: [{
                label: 'Tickets Created',
                data: [12, 19, 3, 5, 2, 3],
                backgroundColor: 'rgba(59, 130, 246, 0.5)',
                borderColor: 'rgba(59, 130, 246, 1)',
                borderWidth: 1
            }]
        },
        options: {
            scales: {
                y: {
                    beginAtZero: true
                }
            }
        }
    });
}

// Populate support staff dropdown
function populateSupportStaffDropdown(staff) {
    const dropdown = document.getElementById('assignee-select');
    if (!dropdown) return;

    // Clear existing options except the first one
    while (dropdown.options.length > 1) {
        dropdown.remove(1);
    }

    // Add staff options
    staff.forEach(person => {
        const option = document.createElement('option');
        option.value = person.id;
        option.textContent = `${person.firstName} ${person.lastName} (${person.role})`;
        dropdown.appendChild(option);
    });
}

// Populate templates dropdown
function populateTemplatesDropdown(templates) {
    const dropdown = document.getElementById('response-templates');
    if (!dropdown) return;

    // Clear existing options except the first one
    while (dropdown.options.length > 1) {
        dropdown.remove(1);
    }

    // Add template options
    templates.forEach(template => {
        const option = document.createElement('option');
        option.value = template.id;
        option.textContent = template.title;
        dropdown.appendChild(option);
    });
}

// Add reply to UI
function addReplyToUI(reply) {
    const repliesContainer = document.getElementById('ticket-replies');
    if (!repliesContainer) return;

    const replyElement = document.createElement('div');
    replyElement.className = `bg-white rounded-lg shadow-md p-4 mb-4 ${reply.internal ? 'border-l-4 border-yellow-400' : ''}`;

    const replyDate = new Date(reply.createdAt).toLocaleString();

    replyElement.innerHTML = `
        <div class="flex justify-between items-start mb-2">
            <div class="font-semibold">${reply.authorName}</div>
            <div class="text-sm text-gray-500">${replyDate}</div>
        </div>
        <div class="text-gray-700">${reply.message}</div>
        ${reply.internal ? '<div class="mt-2 text-sm text-yellow-600"><i class="fas fa-lock"></i> Internal Note</div>' : ''}
    `;

    repliesContainer.appendChild(replyElement);

    // Scroll to the new reply
    replyElement.scrollIntoView({ behavior: 'smooth' });
}

// Clear file preview
function clearFilePreview() {
    const preview = document.getElementById('file-preview');
    if (preview) {
        preview.innerHTML = '';
    }

    const fileInput = document.getElementById('file-upload');
    if (fileInput) {
        fileInput.value = '';
    }
}

// Export functions for global access
window.handleTicketSubmit = handleTicketSubmit;
window.handleReplySubmit = handleReplySubmit;
window.handleFileUpload = handleFileUpload;
window.handleTicketSearch = handleTicketSearch;
window.filterTickets = filterTickets;
window.clearFilePreview = clearFilePreview;