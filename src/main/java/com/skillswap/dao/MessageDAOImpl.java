package com.skillswap.dao;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.query.Query;
import org.springframework.stereotype.Repository;

import com.skillswap.model.Message;

@Repository
public class MessageDAOImpl implements MessageDAO {

	private SessionFactory sessionFactory;

	public MessageDAOImpl(SessionFactory session) {
		this.sessionFactory = session;
	}

	@Override
	public Message addMessage(Message message) {
		Session session = sessionFactory.getCurrentSession();
		session.persist(message);
		session.flush();
		return message;

	}

	@Override
	public List<Message> findMessagesByChatId(int chatId) {
		Session session = sessionFactory.getCurrentSession();
		Query<Message> query = session.createQuery(
				"from Message m where m.chat.id = :chatId order by m.id", Message.class);
		query.setParameter("chatId", chatId);
		return query.getResultList();
	}

}
