package com.skillswap.dao;

import java.util.List;

import com.skillswap.model.Message;

public interface MessageDAO {

	Message addMessage(Message message);

	List<Message> findMessagesByChatId(int chatId);

}
