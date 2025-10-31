package com.skillswap.controller.dto;

/**
 * Payload for accepting or rejecting a pending request.
 */
public class RespondSkillRequestDto {

    private int requestId;
    private String action;

    public RespondSkillRequestDto() {
    }

    public int getRequestId() {
        return requestId;
    }

    public void setRequestId(int requestId) {
        this.requestId = requestId;
    }

    public String getAction() {
        return action;
    }

    public void setAction(String action) {
        this.action = action;
    }
}
