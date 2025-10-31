package com.skillswap.controller.dto;

public class SendChatMessageRequest {

    private String messageText;

    public SendChatMessageRequest() {
    }

    public String getMessageText() {
        return messageText;
    }

    public void setMessageText(String messageText) {
        this.messageText = messageText;
    }
}
