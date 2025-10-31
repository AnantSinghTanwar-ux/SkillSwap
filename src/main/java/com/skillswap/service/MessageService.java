package com.skillswap.service;

import java.util.List;

import com.skillswap.model.Message;

public interface MessageService {

	Message saveMessage(Message message);

	List<Message> getMessagesForChat(int chatId);

}
