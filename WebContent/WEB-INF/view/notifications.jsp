<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
            <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
    
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Notifications</title>
 <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css"
        integrity="sha384-xOolHFLEh07PJGoPkLv1IbcEPTNtaed2xpHsD9ESMhqIYd0nLMwNLD69Npy4HI+N" crossorigin="anonymous">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/4.7.0/css/font-awesome.css"
        integrity="sha512-5A8nwdMOWrSz20fDsjczgUidUBR8liPYU+WymTZP1lmY9G6Oc7HlZv156XqnsgNUzTyMefFTcsFH/tnJE/+xBg=="
        crossorigin="anonymous" referrerpolicy="no-referrer" />
</head>
<body>

	    
<div class="container mt-4">

    <h3 class="text-center mb-4">Notifications</h3>

    <div id="notificationsAlert" class="alert d-none" role="alert"></div>

    <table class="table table-bordered align-middle">
        <thead>
            <tr>
                <th>Sender</th>
                <th>Skill</th>
                <th>Status</th>
                <th>Next Step</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="req" items="${receivedRequests}">
                <tr data-request-id="${req.id}" data-status="${req.status}" data-chat-id="${chatLookup[req.id]}">
                    <td>${req.sender.firstName} ${req.sender.lastName}</td>
                    <td>${req.notifications.skill.skillName}</td>
                    <td class="status-cell">
                        <span class="badge
                            <c:choose>
                                <c:when test="${req.status == 'ACCEPTED'}"> bg-success</c:when>
                                <c:when test="${req.status == 'PENDING'}"> bg-warning text-dark</c:when>
                                <c:when test="${req.status == 'REJECTED'}"> bg-dark</c:when>
                                <c:when test="${req.status == 'CANCELLED'}"> bg-secondary</c:when>
                                <c:otherwise> bg-secondary</c:otherwise>
                            </c:choose>">
                            <c:choose>
                                <c:when test="${req.status == 'ACCEPTED'}">Accepted</c:when>
                                <c:when test="${req.status == 'PENDING'}">Pending</c:when>
                                <c:when test="${req.status == 'REJECTED'}">Rejected</c:when>
                                <c:when test="${req.status == 'CANCELLED'}">Cancelled</c:when>
                                <c:otherwise>Unknown</c:otherwise>
                            </c:choose>
                        </span>
                    </td>
                    <td class="next-step">
                        <c:choose>
                            <c:when test="${req.status == 'ACCEPTED' && chatLookup[req.id] ne null}">
                                <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/user/chats/${chatLookup[req.id]}">Open Chat</a>
                            </c:when>
                            <c:when test="${req.status == 'ACCEPTED'}">
                                <span class="text-muted small">Chat will open shortly</span>
                            </c:when>
                            <c:when test="${req.status == 'REJECTED'}">
                                <span class="text-muted small">Request declined</span>
                            </c:when>
                            <c:when test="${req.status == 'CANCELLED'}">
                                <span class="text-muted small">Sender cancelled the request</span>
                            </c:when>
                            <c:otherwise>
                                <span class="text-muted small">Awaiting your response</span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <div class="btn-group btn-group-sm" role="group">
                            <button type="button"
                                    class="btn btn-success respond-btn"
                                    data-action="ACCEPT"
                                    data-request-id="${req.id}"
                                    <c:if test="${req.status != 'PENDING'}">disabled</c:if>>Accept</button>
                            <button type="button"
                                    class="btn btn-danger respond-btn"
                                    data-action="REJECT"
                                    data-request-id="${req.id}"
                                    <c:if test="${req.status != 'PENDING'}">disabled</c:if>>Reject</button>
                        </div>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js"
                integrity="sha384-Fy6S3B9q64WdZWQUiU+q4/2Lc9npb8tCaSX9FK7E8HnRr0Jz8D6OP9dO5Vg3Q9ct"
                crossorigin="anonymous"></script>

<script>
    const contextPath = '${pageContext.request.contextPath}';
    const notificationsAlert = document.getElementById('notificationsAlert');

    const statusClasses = {
        PENDING: 'badge bg-warning text-dark',
        ACCEPTED: 'badge bg-success',
        REJECTED: 'badge bg-dark',
        CANCELLED: 'badge bg-secondary'
    };

    const statusLabels = {
        PENDING: 'Pending',
        ACCEPTED: 'Accepted',
        REJECTED: 'Rejected',
        CANCELLED: 'Cancelled'
    };

    const nextStepMessages = {
        PENDING: 'Awaiting your response',
        REJECTED: 'Request declined',
        CANCELLED: 'Sender cancelled the request'
    };

    function showAlert(target, message, type) {
        if (!target) {
            return;
        }
        target.className = `alert alert-${type}`;
        target.textContent = message;
    }

    function renderNextStep(cell, status, data) {
        if (!cell) {
            return;
        }

        if (status === 'ACCEPTED') {
            const row = cell.closest('tr');
            const chatId = data && data.chatId ? data.chatId : row.dataset.chatId;
            if (chatId) {
                cell.innerHTML = `<a class="btn btn-sm btn-outline-secondary" href="${contextPath}/user/chats/${chatId}">Open Chat</a>`;
            } else {
                cell.innerHTML = '<span class="text-muted small">Chat will open shortly</span>';
            }
            return;
        }

        const message = nextStepMessages[status] || 'Waiting for sender';
        cell.innerHTML = `<span class="text-muted small">${message}</span>`;
    }

    function refreshRow(row, status, data) {
        const normalized = status && status.length ? status : 'PENDING';
        row.dataset.status = normalized;
        if (data && data.chatId) {
            row.dataset.chatId = data.chatId;
        }

        const badge = row.querySelector('.status-cell .badge');
        if (badge) {
            badge.className = statusClasses[normalized] || 'badge bg-secondary';
            badge.textContent = statusLabels[normalized] || normalized;
        }

        row.querySelectorAll('.respond-btn').forEach((btn) => {
            btn.disabled = normalized !== 'PENDING';
        });

        const nextStepCell = row.querySelector('.next-step');
        renderNextStep(nextStepCell, normalized, data);
    }

    document.addEventListener('DOMContentLoaded', () => {
        document.querySelectorAll('.respond-btn').forEach((button) => {
            button.addEventListener('click', async () => {
                if (button.disabled) {
                    return;
                }

                const requestId = Number(button.dataset.requestId);
                const action = button.dataset.action;
                const row = document.querySelector(`tr[data-request-id="${requestId}"]`);

                try {
                    const response = await fetch(`${contextPath}/user/skillrequest/accept`, {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json'
                        },
                        body: JSON.stringify({ requestId, action })
                    });

                    const payload = await response.json();
                    if (!response.ok) {
                        throw new Error(payload.message || 'Unable to update the request.');
                    }

                    const nextStatus = payload.data && payload.data.status
                        ? payload.data.status
                        : (action === 'ACCEPT' ? 'ACCEPTED' : 'REJECTED');
                    refreshRow(row, nextStatus, payload.data || null);
                    showAlert(notificationsAlert, payload.message, 'success');
                } catch (error) {
                    showAlert(notificationsAlert, error.message, 'danger');
                }
            });
        });
    });
</script>

</body>


</html>