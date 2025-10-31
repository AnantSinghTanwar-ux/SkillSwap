<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
    <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
    
    
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>SkillSwap Dashboard</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" crossorigin="anonymous">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css" integrity="sha512-u7H6BqJzi10BGSAdoo6gWQBaIj++ImQxGc1dQc5sKXc5teLoI0lp4rWuIwoMvV7lidh+NangNh4pW7x1YgnL2g==" crossorigin="anonymous" referrerpolicy="no-referrer" />
    <style>
        :root {
            --light-bg: #f8f9fa;
            --light-card: #ffffff;
            --light-accent: #007bff;
            --dark-bg: #121212;
            --dark-card: #1e1e1e;
            --dark-accent: #00bfa6;
        }

        body.dashboard-body {
            min-height: 100vh;
            background: linear-gradient(135deg, rgba(0, 123, 255, 0.25), rgba(0, 191, 166, 0.3));
            transition: background 0.4s ease, color 0.4s ease;
        }

        body[data-theme='dark'] {
            background: linear-gradient(135deg, rgba(18, 18, 18, 0.95), rgba(30, 30, 30, 0.95));
            color: #ffffff;
        }

        body[data-theme='dark'] .card,
        body[data-theme='dark'] .info-tile,
        body[data-theme='dark'] .section-wrapper {
            background-color: var(--dark-card);
            color: #ffffff;
            box-shadow: 0 16px 40px rgba(0, 0, 0, 0.35);
        }

        body[data-theme='dark'] .btn-accent {
            background-color: var(--dark-accent);
            border-color: var(--dark-accent);
        }

        .dashboard-container {
            max-width: 1200px;
        }

        .header-wrapper {
            background: rgba(255, 255, 255, 0.8);
            border-radius: 18px;
            backdrop-filter: blur(16px);
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.08);
            transition: background 0.4s ease;
        }

        body[data-theme='dark'] .header-wrapper {
            background: rgba(30, 30, 30, 0.85);
        }

        .section-wrapper {
            background: rgba(255, 255, 255, 0.9);
            border-radius: 18px;
            box-shadow: 0 12px 45px rgba(0, 0, 0, 0.08);
            padding: 24px;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }

        .section-wrapper:hover {
            transform: translateY(-4px);
            box-shadow: 0 18px 55px rgba(0, 0, 0, 0.12);
        }

        .info-tile {
            border-radius: 16px;
            padding: 24px;
            background: rgba(255, 255, 255, 0.95);
            box-shadow: 0 16px 40px rgba(0, 0, 0, 0.08);
            transition: transform 0.3s ease;
        }

        .info-tile:hover {
            transform: translateY(-3px);
        }

        .dark-toggle {
            border-radius: 999px;
            padding: 6px 16px;
        }

        .badge-pill {
            border-radius: 999px;
        }

        .fade-section {
            opacity: 0;
            transform: translateY(20px);
            transition: opacity 0.45s ease, transform 0.45s ease;
        }

        .fade-section.appear {
            opacity: 1;
            transform: translateY(0);
        }

        .loader-backdrop {
            position: fixed;
            inset: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            background: rgba(248, 249, 250, 0.75);
            z-index: 2000;
            transition: opacity 0.3s ease;
        }

        body[data-theme='dark'] .loader-backdrop {
            background: rgba(18, 18, 18, 0.75);
        }

        .loader-backdrop.hidden {
            opacity: 0;
            pointer-events: none;
        }

        .list-unstyled li {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 14px;
            border-radius: 12px;
            background-color: rgba(248, 249, 250, 0.8);
            margin-bottom: 10px;
            transition: background 0.3s ease;
        }

        body[data-theme='dark'] .list-unstyled li {
            background-color: rgba(18, 18, 18, 0.6);
        }
    </style>
</head>

<body class="dashboard-body" data-theme="light">
<div id="pageLoader" class="loader-backdrop">
    <div class="spinner-border text-primary" role="status">
        <span class="visually-hidden">Loading dashboard...</span>
    </div>
</div>

<div class="container py-4 dashboard-container">
    <div class="header-wrapper p-4 mb-4 d-flex flex-column flex-md-row gap-3 justify-content-between align-items-md-center">
        <div>
            <p class="mb-1 text-muted">Dashboard</p>
            <h1 class="fw-bold mb-1">Welcome back, <c:out value="${user.firstName}"/>!</h1>
            <p class="mb-0 text-muted">
                <c:out value="${user.userDetails != null ? user.userDetails.location : 'Unknown Location'}"/>
            </p>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button id="themeToggle" type="button" class="btn btn-outline-dark dark-toggle">
                <i class="fa-solid fa-moon me-2"></i>
                <span>Dark mode</span>
            </button>
            <a href="${pageContext.request.contextPath}/user/profile" class="btn btn-outline-primary">
                <i class="fa-solid fa-user me-2"></i>Go to Profile
            </a>
            <a href="${pageContext.request.contextPath}/user/logout" class="btn btn-danger">
                <i class="fa-solid fa-right-from-bracket me-2"></i>Log Out
            </a>
        </div>
    </div>

    <div class="row g-4 mb-4">
        <div class="col-md-4 fade-section">
            <div class="info-tile h-100">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <h5 class="mb-0">Skills Offered</h5>
                    <span class="badge bg-primary badge-pill">${offeredSkills}</span>
                </div>
                <ul class="list-unstyled mb-0">
                    <c:choose>
                        <c:when test="${not empty offeredSkillDetails}">
                            <c:forEach var="skill" items="${offeredSkillDetails}">
                                <li>
                                    <span><i class="fa-solid fa-check text-success me-2"></i>${skill.skill ne null ? skill.skill.skillName : 'Skill unavailable'}</span>
                                    <span class="text-muted">${skill.level}</span>
                                </li>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <li><span class="text-muted">You have not added any skills yet.</span></li>
                        </c:otherwise>
                    </c:choose>
                </ul>
            </div>
        </div>

        <div class="col-md-4 fade-section">
            <div class="info-tile h-100">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <h5 class="mb-0">Skills Wanted</h5>
                    <span class="badge bg-info text-dark badge-pill">${wantedSkills}</span>
                </div>
                <ul class="list-unstyled mb-0">
                    <c:choose>
                        <c:when test="${not empty wantedSkillDetails}">
                            <c:forEach var="skill" items="${wantedSkillDetails}">
                                <li>
                                    <span><i class="fa-solid fa-star text-warning me-2"></i>${skill.skill ne null ? skill.skill.skillName : 'TBD'}</span>
                                    <span class="text-muted">Looking for a swap</span>
                                </li>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <li><span class="text-muted">Add skills you'd like to learn.</span></li>
                        </c:otherwise>
                    </c:choose>
                </ul>
            </div>
        </div>

        <div class="col-md-4 fade-section">
            <div class="info-tile h-100">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <h5 class="mb-0">Pending Notifications</h5>
                    <span class="badge bg-danger badge-pill">${pendingCount}</span>
                </div>
                <p class="text-muted mb-3">Stay on top of incoming swap requests so you never miss an opportunity.</p>
                <div class="d-grid gap-2">
                    <a href="${pageContext.request.contextPath}/user/notifications" class="btn btn-accent btn-primary">
                        <i class="fa-solid fa-bell me-2"></i>View Notifications
                    </a>
                    <a href="${pageContext.request.contextPath}/user/chats" class="btn btn-outline-secondary">
                        <i class="fa-solid fa-comments me-2"></i>Open Chats
                    </a>
                </div>
            </div>
        </div>
    </div>

    <div class="row g-4">
        <div class="col-lg-6 fade-section">
            <div class="section-wrapper h-100">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h4 class="mb-0">Latest Requests</h4>
                    <a class="btn btn-sm btn-outline-primary" href="${pageContext.request.contextPath}/user/myRequests">View all</a>
                </div>
                <c:choose>
                    <c:when test="${not empty receivedRequests}">
                        <ul class="list-unstyled mb-0">
                            <c:forEach var="request" items="${receivedRequests}" varStatus="loop">
                                <c:if test="${loop.index < 5}">
                                    <li>
                                        <div>
                                            <strong>${request.sender.firstName} ${request.sender.lastName}</strong>
                                            <small class="d-block text-muted">${request.notifications ne null and request.notifications.skill ne null ? request.notifications.skill.skillName : 'Skill swap request'}</small>
                                        </div>
                                        <span class="badge ${request.status == 'PENDING' ? 'bg-warning text-dark' : (request.status == 'ACCEPTED' ? 'bg-success' : 'bg-secondary')}">
                                            ${request.status}
                                        </span>
                                    </li>
                                </c:if>
                            </c:forEach>
                        </ul>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center text-muted py-4">
                            <i class="fa-solid fa-inbox mb-2 fa-2x"></i>
                            <p class="mb-0">No incoming requests yet.</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <div class="col-lg-6 fade-section">
            <div class="section-wrapper h-100">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h4 class="mb-0">Quick Chats</h4>
                    <a class="btn btn-sm btn-outline-primary" href="${pageContext.request.contextPath}/user/chats">Open conversations</a>
                </div>
                <c:choose>
                    <c:when test="${not empty chatSummaries}">
                        <ul class="list-unstyled mb-0">
                            <c:forEach var="chat" items="${chatSummaries}" varStatus="loop">
                                <c:if test="${loop.index < 5}">
                                    <li>
                                        <div>
                                            <strong>
                                                <c:choose>
                                                    <c:when test="${chat.userSender.id eq user.id}">
                                                        ${chat.userReceiver.firstName} ${chat.userReceiver.lastName}
                                                    </c:when>
                                                    <c:otherwise>
                                                        ${chat.userSender.firstName} ${chat.userSender.lastName}
                                                    </c:otherwise>
                                                </c:choose>
                                            </strong>
                                            <small class="d-block text-muted">Tap to continue the conversation.</small>
                                        </div>
                                        <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/user/chats/${chat.id}">Open</a>
                                    </li>
                                </c:if>
                            </c:forEach>
                        </ul>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center text-muted py-4">
                            <i class="fa-solid fa-message mb-2 fa-2x"></i>
                            <p class="mb-0">Start chatting once a request is accepted.</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <div class="section-wrapper mt-4 fade-section">
        <div class="row g-4 align-items-center">
            <div class="col-md-8">
                <h4 class="fw-semibold">Keep growing your network</h4>
                <p class="text-muted mb-0">Send tailored requests to SkillSwappers that match your learning goals. Share what you know, learn what you love.</p>
            </div>
            <div class="col-md-4 text-md-end">
                <a href="${pageContext.request.contextPath}/user/sendRequests" class="btn btn-lg btn-primary">
                    <i class="fa-solid fa-paper-plane me-2"></i>Send swap request
                </a>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" crossorigin="anonymous"></script>
<script>
    (function() {
        const loader = document.getElementById('pageLoader');
        const themeToggle = document.getElementById('themeToggle');
        const storedTheme = localStorage.getItem('skillswap-theme');
        const body = document.body;

        function applyTheme(theme) {
            body.setAttribute('data-theme', theme);
            const icon = themeToggle.querySelector('i');
            const label = themeToggle.querySelector('span');
            if (theme === 'dark') {
                icon.classList.remove('fa-moon');
                icon.classList.add('fa-sun');
                label.textContent = 'Light mode';
            } else {
                icon.classList.remove('fa-sun');
                icon.classList.add('fa-moon');
                label.textContent = 'Dark mode';
            }
        }

        if (storedTheme) {
            applyTheme(storedTheme);
        }

        themeToggle.addEventListener('click', () => {
            const current = body.getAttribute('data-theme') === 'dark' ? 'dark' : 'light';
            const nextTheme = current === 'dark' ? 'light' : 'dark';
            applyTheme(nextTheme);
            localStorage.setItem('skillswap-theme', nextTheme);
        });

        window.addEventListener('DOMContentLoaded', () => {
            const sections = document.querySelectorAll('.fade-section');
            sections.forEach((section, idx) => {
                setTimeout(() => section.classList.add('appear'), idx * 120);
            });
            setTimeout(() => loader.classList.add('hidden'), 300);
        });

        if (!loader || !themeToggle) {
            console.error('Dashboard: critical UI elements are missing.');
        }
    })();
</script>
</body>
</html>