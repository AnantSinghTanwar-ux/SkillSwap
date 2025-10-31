<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SkillSwap · Chats</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css"
          integrity="sha384-xOolHFLEh07PJGoPkLv1IbcEPTNtaed2xpHsD9ESMhqIYd0nLMwNLD69Npy4HI+N" crossorigin="anonymous">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/main.css">
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-light app-navbar shadow-sm">
    <div class="container-fluid px-4">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/user/dashboard">SkillSwap</a>
        <button class="navbar-toggler" type="button" data-toggle="collapse" data-target="#appNav"
                aria-controls="appNav" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="appNav">
            <ul class="navbar-nav mr-auto">
                <li class="nav-item">
                    <a class="nav-link" href="${pageContext.request.contextPath}/user/dashboard">Dashboard</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="${pageContext.request.contextPath}/user/profile">Profile</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="${pageContext.request.contextPath}/user/sendRequests">Requests</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="${pageContext.request.contextPath}/user/notifications">Notifications</a>
                </li>
                <li class="nav-item active">
                    <a class="nav-link" href="${pageContext.request.contextPath}/user/chats">Chats</a>
                </li>
            </ul>

            <div class="d-flex align-items-center gap-3">
                <button type="button" class="theme-toggle" data-theme-toggle aria-label="Toggle color theme"></button>
                <a class="btn btn-outline-modern" href="${pageContext.request.contextPath}/user/logout">Logout</a>
            </div>
        </div>
    </div>
</nav>

<main class="page-shell">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <a href="#" class="back-to-dashboard" data-back-to-dashboard data-base-url="${pageContext.request.contextPath}">
            <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                <path d="M15 18L9 12L15 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
            </svg>
            Back to dashboard
        </a>
        <h1 class="h4 mb-0">Conversations</h1>
    </div>

    <section class="app-card">
        <h2 class="h5">Recent chats</h2>
        <p class="text-muted">Continue sharing knowledge with your learning partners.</p>

        <c:set var="renderedChat" value="false" />

        <div class="list-group list-group-flush mt-3">
            <c:forEach var="chat" items="${chats}">
                <c:set var="isSender" value="${chat.userSender ne null and chat.userSender.id == currentUser.id}" />
                <c:set var="other" value="${isSender ? chat.userReceiver : chat.userSender}" />
                <c:if test="${not empty other}">
                    <c:set var="renderedChat" value="true" />
                    <a class="list-group-item d-flex justify-content-between align-items-center"
                       href="${pageContext.request.contextPath}/user/chats/${chat.id}">
                        <div class="d-flex align-items-center" style="gap:0.75rem;">
                            <img src="${pageContext.request.contextPath}/user/photo/${other.id}"
                                 alt="${other.fullName}" style="width:52px;height:52px;border-radius:50%;object-fit:cover;"
                                 onerror="this.style.display='none'">
                            <div>
                                <strong><c:out value="${other.fullName}" /></strong>
                                <p class="mb-0 text-muted small">Tap to open chat</p>
                            </div>
                        </div>
                        <span class="btn btn-outline-modern btn-sm">Open</span>
                    </a>
                </c:if>
            </c:forEach>
        </div>

        <c:if test="${not renderedChat}">
            <div class="empty-state">
                <h2 class="h5">No conversations yet</h2>
                <p class="text-muted mb-0">Once a request is accepted, your chat will appear here.</p>
            </div>
        </c:if>
    </section>
</main>

<footer class="footer">
    <p>&copy; ${pageContext.request.serverName} SkillSwap. Built to connect learners and mentors worldwide.</p>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js"
        integrity="sha384-Fy6S3B9q64WdZWQUiU+q4/2Lc9npb8tCaSX9FK7E8HnRr0Jz8D6OP9dO5Vg3Q9ct"
        crossorigin="anonymous"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>

</body>
</html>
