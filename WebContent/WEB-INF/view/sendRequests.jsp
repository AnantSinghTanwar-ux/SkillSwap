<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
        <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
    
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Requests</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css"
        integrity="sha384-xOolHFLEh07PJGoPkLv1IbcEPTNtaed2xpHsD9ESMhqIYd0nLMwNLD69Npy4HI+N" crossorigin="anonymous">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/4.7.0/css/font-awesome.css"
        integrity="sha512-5A8nwdMOWrSz20fDsjczgUidUBR8liPYU+WymTZP1lmY9G6Oc7HlZv156XqnsgNUzTyMefFTcsFH/tnJE/+xBg=="
        crossorigin="anonymous" referrerpolicy="no-referrer" />
<style>
    .candidate-row {
        gap: 12px;
    }

    .candidate-actions {
        gap: 8px;
    }

    .status-badge {
        min-width: 110px;
        text-align: center;
    }

    @media (max-width: 767.98px) {
        .candidate-actions {
            width: 100%;
            justify-content: flex-start;
        }
    }
</style>
</head>
<body>


	<div class="container mx-auto mt-3">
	<h3 class="text-center mb-4">Send Requests</h3>
    <!-- Search -->
    <div class="w-50 mx-auto">
        <form method="get" action="${pageContext.request.contextPath}/user/sendRequests">
            <div class="input-group mb-3 mt-3">
                <select class="form-control" name="skillId" required>
                    <option value="" disabled selected>Choose Wanted Skill</option>
                    <c:forEach var="wanted" items="${wantedSkills}">
                        <c:if test="${wanted.skill != null}">
                            <option value="${wanted.skill.id}">
                                ${wanted.skill.skillName}
                            </option>
                        </c:if>
                    </c:forEach>
                </select>
                <button class="btn btn-outline-secondary ml-2" type="submit">Search</button>
            </div>
        </form>

       <div id="sendRequestAlert" class="alert d-none mt-3" role="alert"></div>

    <c:if test="${not empty candidateRequests}">
        <h5 class="mb-3">Users offering ${selectedSkill.skillName}:</h5>
        <ul class="list-group" id="candidateList">
            <c:forEach var="view" items="${candidateRequests}">
            	<c:set var="status" value="${view.status}" />
                <li class="list-group-item d-flex flex-column flex-md-row justify-content-between align-items-start candidate-row"
                    data-candidate-id="${view.candidate.id}"
                    data-status="${status != null ? status : 'NEW'}">
                    <div class="flex-fill">
                        <div class="font-weight-bold">${view.candidate.firstName} ${view.candidate.lastName}</div>
                        <div class="text-muted small">Level: ${view.proficiencyLevel}</div>
                        <div class="mt-2">
                            <span class="badge status-badge
                                <c:choose>
                                    <c:when test="${status == 'PENDING'}">bg-warning text-dark</c:when>
                                    <c:when test="${status == 'ACCEPTED'}">bg-success</c:when>
                                    <c:when test="${status == 'REJECTED'}">bg-dark</c:when>
                                    <c:when test="${status == 'CANCELLED'}">bg-secondary</c:when>
                                    <c:otherwise>bg-secondary</c:otherwise>
                                </c:choose>">
                                <c:choose>
                                    <c:when test="${status == 'PENDING'}">Pending</c:when>
                                    <c:when test="${status == 'ACCEPTED'}">Accepted</c:when>
                                    <c:when test="${status == 'REJECTED'}">Rejected</c:when>
                                    <c:when test="${status == 'CANCELLED'}">Cancelled</c:when>
                                    <c:otherwise>Not sent yet</c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                    </div>
                    <div class="d-flex flex-wrap align-items-center candidate-actions">
                        <button type="button"
                                class="btn btn-sm send-btn ${view.sendDisabled ? 'btn-success' : 'btn-info'}"
                                data-receiver-id="${view.candidate.id}"
                                data-skill-id="${selectedSkill.id}"
                                data-status="${status != null ? status : ''}"
                                data-request-id="${view.requestId != null ? view.requestId : ''}"
                                <c:if test="${view.sendDisabled}">disabled</c:if>>
                            <c:choose>
                                <c:when test="${status == 'PENDING'}">Pending</c:when>
                                <c:when test="${status == 'ACCEPTED'}">Accepted</c:when>
                                <c:when test="${status == 'REJECTED' or status == 'CANCELLED'}">Resend</c:when>
                                <c:otherwise>Send</c:otherwise>
                            </c:choose>
                        </button>
                        <c:if test="${view.chatId ne null}">
                            <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/user/chats/${view.chatId}">
                                Open Chat
                            </a>
                        </c:if>
                    </div>
                </li>
            </c:forEach>
        </ul>
    </c:if>

    <c:if test="${empty candidateRequests && selectedSkill != null}">
        <div class="alert alert-info mt-3">No SkillSwappers found for this skill yet. Try another skill or adjust your skill preferences.</div>
    </c:if>



        <div class="d-flex justify-content-end mt-3">
            <a class="btn btn-light" href="dashboard" role="button">Back</a>
        </div>
    </div>
</div>






	
</body>



<script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js"
    integrity="sha384-Fy6S3B9q64WdZWQUiU+q4/2Lc9npb8tCaSX9FK7E8HnRr0Jz8D6OP9dO5Vg3Q9ct"
    crossorigin="anonymous"></script>

<script>
    const contextPath = '${pageContext.request.contextPath}';
    const sendAlert = document.getElementById('sendRequestAlert');

    const statusLabels = {
        NEW: 'Not sent yet',
        PENDING: 'Pending',
        ACCEPTED: 'Accepted',
        REJECTED: 'Rejected',
        CANCELLED: 'Cancelled'
    };

    const statusClasses = {
        NEW: 'badge status-badge bg-secondary',
        PENDING: 'badge status-badge bg-warning text-dark',
        ACCEPTED: 'badge status-badge bg-success',
        REJECTED: 'badge status-badge bg-dark',
        CANCELLED: 'badge status-badge bg-secondary'
    };

    function showAlert(target, message, type) {
        if (!target) {
            return;
        }
        target.className = `alert alert-${type} mt-3`;
        target.textContent = message;
    }

    function normalizeStatus(status) {
        return status && status.length ? status : 'NEW';
    }

    function getButtonLabel(status) {
        switch (status) {
            case 'PENDING':
                return 'Pending';
            case 'ACCEPTED':
                return 'Accepted';
            case 'REJECTED':
            case 'CANCELLED':
                return 'Resend';
            default:
                return 'Send';
        }
    }

    function updateStatus(row, status) {
        const normalized = normalizeStatus(status);
        row.dataset.status = normalized;
        const badge = row.querySelector('.status-badge');
        if (!badge) {
            return;
        }
        badge.className = statusClasses[normalized] || statusClasses.NEW;
        badge.textContent = statusLabels[normalized] || statusLabels.NEW;
    }

    function applyButtonState(button, status) {
        const normalized = normalizeStatus(status);
        button.textContent = getButtonLabel(normalized);
        if (normalized === 'PENDING' || normalized === 'ACCEPTED') {
            button.classList.remove('btn-info');
            button.classList.add('btn-success');
            button.disabled = true;
        } else {
            button.classList.remove('btn-success');
            button.classList.add('btn-info');
            button.disabled = false;
        }
        button.dataset.status = normalized === 'NEW' ? '' : normalized;
    }

    document.addEventListener('DOMContentLoaded', () => {
        document.querySelectorAll('.send-btn').forEach((button) => {
            button.addEventListener('click', async () => {
                if (button.disabled) {
                    return;
                }

                const receiverId = Number(button.dataset.receiverId);
                const skillId = Number(button.dataset.skillId);
                const row = button.closest('li[data-candidate-id]');
                const previousStatus = row ? row.dataset.status : 'NEW';

                applyButtonState(button, 'PENDING');
                if (row) {
                    updateStatus(row, 'PENDING');
                }

                try {
                    const response = await fetch(`${contextPath}/user/skillrequest/send`, {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json'
                        },
                        body: JSON.stringify({ receiverId, skillId })
                    });

                    const payload = await response.json();
                    if (!response.ok) {
                        throw new Error(payload.message || 'Unable to send request.');
                    }

                    const status = payload.data && payload.data.status ? payload.data.status : 'PENDING';
                    if (row) {
                        updateStatus(row, status);
                    }
                    applyButtonState(button, status);
                    if (payload.data && payload.data.requestId) {
                        button.dataset.requestId = payload.data.requestId;
                    }
                    showAlert(sendAlert, payload.message, 'success');
                } catch (error) {
                    if (row) {
                        updateStatus(row, previousStatus);
                    }
                    applyButtonState(button, previousStatus);
                    showAlert(sendAlert, error.message, 'danger');
                }
            });
        });
    });
</script>
    
    
 



</html>