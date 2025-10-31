package com.skillswap.controller.dto;

/**
 * Payload for creating a new skill exchange request.
 */
public class SendSkillRequestDto {

    private int receiverId;
    private Integer skillId;

    public SendSkillRequestDto() {
    }

    public int getReceiverId() {
        return receiverId;
    }

    public void setReceiverId(int receiverId) {
        this.receiverId = receiverId;
    }

    public Integer getSkillId() {
        return skillId;
    }

    public void setSkillId(Integer skillId) {
        this.skillId = skillId;
    }
}
