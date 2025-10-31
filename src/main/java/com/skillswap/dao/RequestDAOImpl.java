package com.skillswap.dao;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.query.Query;
import org.springframework.stereotype.Repository;

import com.skillswap.model.Request;

@Repository
public class RequestDAOImpl implements RequestDAO {

	private SessionFactory sessionFactory;

	public RequestDAOImpl(SessionFactory session) {
		this.sessionFactory = session;
	}

	@Override
	public void saveRequest(Request request) {
		Session session = sessionFactory.getCurrentSession();
		session.merge(request);

	}

	@Override
	public Request findLatestBetweenUsersAndSkill(Integer senderId, Integer receiverId, Integer skillId) {
		Session session = sessionFactory.getCurrentSession();
		return session.createQuery(
				"SELECT r FROM Request r "
						+ "JOIN FETCH r.notifications n "
						+ "JOIN FETCH n.skill s "
						+ "JOIN FETCH r.sender "
						+ "JOIN FETCH r.receiver "
						+ "WHERE r.sender.id = :senderId "
						+ "AND r.receiver.id = :receiverId "
						+ "AND s.id = :skillId "
						+ "ORDER BY r.id DESC",
				Request.class)
				.setParameter("senderId", senderId)
				.setParameter("receiverId", receiverId)
				.setParameter("skillId", skillId)
				.setMaxResults(1)
				.uniqueResult();
	}

	@Override
	public List<Request> findByReceiver(Integer receiverId) {
		Session session = sessionFactory.getCurrentSession();
		Query<Request> query = session.createQuery(
				"SELECT DISTINCT r FROM Request r "
						+ "LEFT JOIN FETCH r.notifications n "
						+ "LEFT JOIN FETCH n.skill "
						+ "LEFT JOIN FETCH r.sender "
						+ "WHERE r.receiver.id = :receiverId "
						+ "ORDER BY r.id DESC",
				Request.class);

		query.setParameter("receiverId", receiverId);
		return query.getResultList();
	}

	@Override
	public List<Request> findBySender(Integer senderId) {
		Session session = sessionFactory.getCurrentSession();
		Query<Request> query = session.createQuery(
				"SELECT DISTINCT r FROM Request r "
						+ "LEFT JOIN FETCH r.notifications n "
						+ "LEFT JOIN FETCH n.skill "
						+ "LEFT JOIN FETCH r.receiver "
						+ "WHERE r.sender.id = :senderId "
						+ "ORDER BY r.id DESC",
				Request.class);

		query.setParameter("senderId", senderId);
		return query.getResultList();
	}

	@Override
	public Request getRequestById(int requestId) {
		Session session = sessionFactory.getCurrentSession();
		return session.get(Request.class, requestId);
	}

}
