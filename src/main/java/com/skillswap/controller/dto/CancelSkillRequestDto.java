package com.skillswap.controller.dto;

/**
 * Payload for cancelling a previously submitted skill request.
 */
public class CancelSkillRequestDto {

    private int requestId;

    public CancelSkillRequestDto() {
    }

    public int getRequestId() {
        return requestId;
    }

    public void setRequestId(int requestId) {
        this.requestId = requestId;
    }
}
