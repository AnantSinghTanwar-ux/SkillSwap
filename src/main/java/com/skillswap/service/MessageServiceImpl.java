package com.skillswap.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.skillswap.dao.MessageDAO;
import com.skillswap.model.Message;

@Service
public class MessageServiceImpl implements MessageService {

	@Autowired
	private MessageDAO messageDao;

	public MessageServiceImpl() {
	}

	@Override
	@Transactional
	public Message saveMessage(Message message) {
		return messageDao.addMessage(message);
	}

	@Override
	@Transactional(readOnly = true)
	public List<Message> getMessagesForChat(int chatId) {
		return messageDao.findMessagesByChatId(chatId);
	}

}
