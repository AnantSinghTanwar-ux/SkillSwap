<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
            <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
    
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>View Requests</title>

<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css"
        integrity="sha384-xOolHFLEh07PJGoPkLv1IbcEPTNtaed2xpHsD9ESMhqIYd0nLMwNLD69Npy4HI+N" crossorigin="anonymous">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/4.7.0/css/font-awesome.css"
        integrity="sha512-5A8nwdMOWrSz20fDsjczgUidUBR8liPYU+WymTZP1lmY9G6Oc7HlZv156XqnsgNUzTyMefFTcsFH/tnJE/+xBg=="
        crossorigin="anonymous" referrerpolicy="no-referrer" />
        
</head>

<style>
.request-td {
    max-width: 200px; 
    white-space: nowrap; 
    overflow: hidden; 
    text-overflow: ellipsis;
}



</style>

<body>

	<div class="container mx-auto mt-3">
    <h3 class="text-center mb-4">My Requests</h3>
    <div id="myRequestsAlert" class="alert d-none" role="alert"></div>

    <c:choose>
        <c:when test="${empty sentRequests}">
            <div class="alert alert-info text-center mt-4">You have not sent any requests yet. Use the Send Requests page to connect with other SkillSwappers.</div>
        </c:when>
        <c:otherwise>
            <table class="table table-bordered text-center align-middle mt-3">
                <thead class="table-light">
                    <tr>
                        <th>Receiver Name</th>
                        <th>Skill</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="req" items="${sentRequests}">
                        <c:set var="status" value="${req.status}" />
                        <tr data-request-id="${req.id}" data-status="${status != null ? status : 'NEW'}">
                            <td class="request-td">
                                ${req.receiver.firstName} ${req.receiver.lastName}
                            </td>
                            <td class="request-td">
                                <c:choose>
                                    <c:when test="${req.notifications != null && req.notifications.skill != null}">
                                        ${req.notifications.skill.skillName}
                                    </c:when>
                                    <c:otherwise>
                                        Unknown skill
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td class="status-cell">
                                <span class="badge
                                    <c:choose>
                                        <c:when test="${status == 'ACCEPTED'}"> bg-success</c:when>
                                        <c:when test="${status == 'PENDING'}"> bg-warning text-dark</c:when>
                                        <c:when test="${status == 'REJECTED'}"> bg-dark</c:when>
                                        <c:when test="${status == 'CANCELLED'}"> bg-secondary</c:when>
                                        <c:otherwise> bg-secondary</c:otherwise>
                                    </c:choose>">
                                    <c:choose>
                                        <c:when test="${status == 'ACCEPTED'}">Accepted</c:when>
                                        <c:when test="${status == 'PENDING'}">Pending</c:when>
                                        <c:when test="${status == 'REJECTED'}">Rejected</c:when>
                                        <c:when test="${status == 'CANCELLED'}">Cancelled</c:when>
                                        <c:otherwise>Not sent</c:otherwise>
                                    </c:choose>
                                </span>
                            </td>
                            <td>
                                <div class="btn-group btn-group-sm" role="group">
                                    <button type="button" class="btn btn-outline-secondary cancel-btn"
                                            data-request-id="${req.id}" <c:if test="${status != 'PENDING'}">disabled</c:if>>Cancel</button>
                                    <c:if test="${status == 'ACCEPTED' && sentChatLookup[req.id] ne null}">
                                        <a class="btn btn-outline-primary"
                                           href="${pageContext.request.contextPath}/user/chats/${sentChatLookup[req.id]}">Open Chat</a>
                                    </c:if>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </c:otherwise>
    </c:choose>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js"
        integrity="sha384-Fy6S3B9q64WdZWQUiU+q4/2Lc9npb8tCaSX9FK7E8HnRr0Jz8D6OP9dO5Vg3Q9ct"
        crossorigin="anonymous"></script>

<script>
    const contextPath = '${pageContext.request.contextPath}';
    const requestsAlert = document.getElementById('myRequestsAlert');

    const badgeClasses = {
        NEW: 'badge bg-secondary',
        PENDING: 'badge bg-warning text-dark',
        ACCEPTED: 'badge bg-success',
        REJECTED: 'badge bg-dark',
        CANCELLED: 'badge bg-secondary'
    };

    const badgeLabels = {
        NEW: 'Not sent',
        PENDING: 'Pending',
        ACCEPTED: 'Accepted',
        REJECTED: 'Rejected',
        CANCELLED: 'Cancelled'
    };

    function showAlert(target, message, type) {
        if (!target) {
            return;
        }
        target.className = `alert alert-${type} mt-3`;
        target.textContent = message;
    }

    function refreshRow(row, status) {
        const normalized = status && status.length ? status : 'NEW';
        row.dataset.status = normalized;
        const badge = row.querySelector('.status-cell .badge');
        if (badge) {
            badge.className = badgeClasses[normalized] || badgeClasses.NEW;
            badge.textContent = badgeLabels[normalized] || badgeLabels.NEW;
        }
        const cancelButton = row.querySelector('.cancel-btn');
        if (cancelButton) {
            cancelButton.disabled = normalized !== 'PENDING';
        }
    }

    document.addEventListener('DOMContentLoaded', () => {
        document.querySelectorAll('.cancel-btn').forEach((button) => {
            button.addEventListener('click', async () => {
                if (button.disabled) {
                    return;
                }

                const requestId = Number(button.dataset.requestId);
                const row = button.closest('tr[data-request-id]');

                try {
                    const response = await fetch(`${contextPath}/user/skillrequest/cancel`, {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json'
                        },
                        body: JSON.stringify({ requestId })
                    });

                    const payload = await response.json();
                    if (!response.ok) {
                        throw new Error(payload.message || 'Unable to cancel the request.');
                    }

                    refreshRow(row, payload.data && payload.data.status ? payload.data.status : 'CANCELLED');
                    showAlert(requestsAlert, payload.message, 'success');
                } catch (error) {
                    showAlert(requestsAlert, error.message, 'danger');
                }
            });
        });
    });
</script>

</body>
</html>