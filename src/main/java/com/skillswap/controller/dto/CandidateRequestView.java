package com.skillswap.controller.dto;

import com.skillswap.model.Request.RequestStatus;
import com.skillswap.model.User;

/**
 * View model used by the send request page to render the candidate list along
 * with
 * the latest request status and optional chat information.
 */
public class CandidateRequestView {

    private final User candidate;
    private final String proficiencyLevel;
    private final RequestStatus status;
    private final Integer requestId;
    private final Integer chatId;

    public CandidateRequestView(User candidate, String proficiencyLevel, RequestStatus status, Integer requestId,
            Integer chatId) {
        this.candidate = candidate;
        this.proficiencyLevel = proficiencyLevel;
        this.status = status;
        this.requestId = requestId;
        this.chatId = chatId;
    }

    public User getCandidate() {
        return candidate;
    }

    public String getProficiencyLevel() {
        return proficiencyLevel;
    }

    public RequestStatus getStatus() {
        return status;
    }

    public Integer getRequestId() {
        return requestId;
    }

    public Integer getChatId() {
        return chatId;
    }

    public boolean isSendDisabled() {
        if (status == null) {
            return false;
        }
        return status == RequestStatus.PENDING || status == RequestStatus.ACCEPTED;
    }

    public boolean canResend() {
        return status == null || status == RequestStatus.REJECTED || status == RequestStatus.CANCELLED;
    }
}
