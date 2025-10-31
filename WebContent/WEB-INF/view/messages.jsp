<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="otherUser" value="${chat.userSender.id == currentUser.id ? chat.userReceiver : chat.userSender}" />
<c:set var="messageCount" value="${fn:length(messages)}" />
<c:set var="lastMessageId" value="${messageCount > 0 ? messages[messageCount - 1].id : 0}" />

<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SkillSwap · Chat</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css"
          crossorigin="anonymous">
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
        <a href="${pageContext.request.contextPath}/user/chats" class="back-to-dashboard">
            <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                <path d="M15 18L9 12L15 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
            </svg>
            Back to chats
        </a>
        <h1 class="h4 mb-0">
            <c:choose>
                <c:when test="${not empty otherUser}">
                    Chat with <c:out value="${otherUser.fullName}" />
                </c:when>
                <c:otherwise>
                    Chat
                </c:otherwise>
            </c:choose>
        </h1>
    </div>

    <section class="chat-shell app-card" data-chat-shell
             data-context-path="${pageContext.request.contextPath}"
             data-chat-id="${chat.id}"
             data-current-user-id="${currentUser.id}"
             data-last-message-id="${lastMessageId}">
        <div class="chat-window" data-message-list>
            <c:forEach var="msg" items="${messages}">
                <div class="message-row ${msg.sender.id == currentUser.id ? 'self' : ''}">
                    <div class="message-bubble">
                        <c:out value="${msg.messageText}" />
                    </div>
                    <span class="message-meta">
                        <c:out value="${msg.sender.id == currentUser.id ? 'You' : (not empty otherUser ? otherUser.firstName : 'Partner')}" /> ·
                        <c:out value="${msg.timestamp}" />
                    </span>
                </div>
            </c:forEach>
        </div>

        <form class="chat-input" data-message-form
              action="${pageContext.request.contextPath}/user/chats/${chat.id}/send"
              method="post">
            <button type="button" class="icon-button" title="Insert emoji" data-emoji-button>😊</button>
            <textarea class="form-control" name="content" placeholder="Type a message..." data-message-input required></textarea>
            <div class="d-flex align-items-center" style="gap:0.5rem;">
                <input type="file" data-file-input hidden>
                <button type="button" class="icon-button" title="Attach a file" data-file-button>📎</button>
                <button type="submit" class="btn btn-primary-modern" data-send-button>Send</button>
            </div>
        </form>

        <div class="app-card" data-emoji-panel hidden style="position:absolute;bottom:120px;right:32px;width:220px;padding:0.5rem;">
            <div class="d-flex flex-wrap" style="gap:0.35rem;">
                <c:forEach var="emoji" items="${fn:split('😀,😁,😂,😊,😍,🤓,🤩,🤝,🔥,💡,🙌,🎯', ',')}">
                    <button type="button" class="icon-button" data-emoji="${emoji}">${emoji}</button>
                </c:forEach>
            </div>
        </div>
    </section>
</main>

<footer class="footer">
    <p>&copy; ${pageContext.request.serverName} SkillSwap. Built to connect learners and mentors worldwide.</p>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js" crossorigin="anonymous"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/chat.js"></script>

</body>
</html>



