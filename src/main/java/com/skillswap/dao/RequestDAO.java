package com.skillswap.dao;

import java.util.List;

import com.skillswap.model.Request;

public interface RequestDAO {

	public void saveRequest(Request request);

	public Request findLatestBetweenUsersAndSkill(Integer senderId, Integer receiverId, Integer skillId);

	public List<Request> findByReceiver(Integer receiverId);

	public List<Request> findBySender(Integer senderId);

	public Request getRequestById(int requestId);

}
