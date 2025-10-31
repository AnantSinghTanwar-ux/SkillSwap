package com.skillswap.controller;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Collectors;

import jakarta.servlet.http.HttpSession;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.skillswap.controller.dto.ApiResponse;
import com.skillswap.controller.dto.CancelSkillRequestDto;
import com.skillswap.controller.dto.CandidateRequestView;
import com.skillswap.controller.dto.ChatMessageDto;
import com.skillswap.controller.dto.RespondSkillRequestDto;
import com.skillswap.controller.dto.SendChatMessageRequest;
import com.skillswap.controller.dto.SendSkillRequestDto;

import com.skillswap.model.Chat;
import com.skillswap.model.Message;
import com.skillswap.model.Notifications;
import com.skillswap.model.Request;
import com.skillswap.model.Request.RequestStatus;
import com.skillswap.model.Skill;
import com.skillswap.model.SkillsOffered;
import com.skillswap.model.SkillsWanted;
import com.skillswap.model.User;
import com.skillswap.model.UserDetails;
import com.skillswap.service.ChatService;
import com.skillswap.service.MessageService;
import com.skillswap.service.NotificationService;
import com.skillswap.service.RequestService;
import com.skillswap.service.SkillService;
import com.skillswap.service.UserService;

// http://localhost:8081/SkillSwap/
@Controller
@RequestMapping("/user")
// http://localhost:8081/SkillSwap/user
public class UserController {

	private static final DateTimeFormatter CHAT_MESSAGE_TIME_FORMATTER = DateTimeFormatter
			.ofPattern("MMM d, yyyy h:mm a", Locale.ENGLISH);

	@Autowired
	private UserService userService;

	@Autowired
	private SkillService skillService;

	@Autowired
	private RequestService requestService;

	@Autowired
	private NotificationService notificationService;

	@Autowired
	private ChatService chatService;

	@Autowired
	private MessageService messageService;

	@GetMapping("/home")
	public String homePage() {
		return "home";
	}

	@GetMapping("/register")
	// http://localhost:8081/SkillSwap/user/register
	public String showRegisterForm(Model model) {
		model.addAttribute("user", new User());
		return "signUp";
	}

	@PostMapping("/register")
	// http://localhost:8081/SkillSwap/user/register
	public String registerUser(@ModelAttribute("user") User user, Model model) {
		if (user.getFirstName() == null || user.getFirstName().trim().isEmpty()) {
			model.addAttribute("errorFN", "First Name is required!");
			return "signUp";
		}

		if (user.getLastName() == null || user.getLastName().trim().isEmpty()) {
			model.addAttribute("errorLN", "Last Name is required!");
			return "signUp";
		}

		if (user.getPassword() == null || user.getPassword().trim().isEmpty()) {
			model.addAttribute("errorP", "Password is required!");
			return "signUp";
		}

		if (user.getEmail() == null || user.getEmail().trim().isEmpty()) {
			model.addAttribute("errorE", "Email is required!");
			return "signUp";
		}

		if (userService.existsByEmail(user.getEmail())) {
			model.addAttribute("errorEE", "Email already exists!");
			return "signUp";
		} else {
			userService.registerUser(user);
			return "redirect:/user/login";
		}

	}

	@GetMapping("/login")
	// http://localhost:8081/SkillSwap/user/login
	public String showLoginForm(Model model) {
		model.addAttribute("user", new User());
		return "signIn";
	}

	@PostMapping("/login")
	// http://localhost:8081/SkillSwap/user/login
	public String signInUser(@ModelAttribute("user") User user, Model model, HttpSession session) {

		if (user.getEmail().isEmpty()) {
			model.addAttribute("loginError", "Please fill Email");
			return "signIn";
		}

		if (user.getPassword().isEmpty()) {
			model.addAttribute("loginError", "Please fill Password");
			return "signIn";
		}
		if (!userService.existsByEmail(user.getEmail().trim())) {
			model.addAttribute("loginError", "Email does not exist");
			return "signIn";
		}

		String password = userService.getPasswordByEmail(user.getEmail().trim());

		if (!password.equals(user.getPassword().trim())) {
			model.addAttribute("loginError", "Invalid password");
			return "signIn";
		}

		session.setAttribute("loggedInUser", user.getEmail());

		return "redirect:/user/dashboard";
	}

	@GetMapping("/dashboard")
	// http://localhost:8081/SkillSwap/user/dashboard
	public String dashboard(HttpSession session, Model model) {

		String email = (String) session.getAttribute("loggedInUser");

		if (email == null) {
			return "redirect:/user/login";
		}

		User user = userService.findByEmail(email);

		int offeredSkills = skillService.getSkillsOfferedById(user.getId());
		int wantedSkills = skillService.getSkillsWantedById(user.getId());

		long pendingCount = requestService.findByReceiver(user.getId()).stream()
				.filter(r -> r.getStatus() == RequestStatus.PENDING)
				.count();

		List<SkillsOffered> offeredSkillDetails = new ArrayList<>(user.getSkillsOffereds());
		List<SkillsWanted> wantedSkillDetails = new ArrayList<>(user.getSkillsWanteds());
		List<Request> receivedRequests = requestService.findByReceiver(user.getId());
		List<Chat> chatSummaries = chatService.getAllChatsByIdForUser(user.getId());

		model.addAttribute("user", user);
		model.addAttribute("offeredSkills", offeredSkills);
		model.addAttribute("wantedSkills", wantedSkills);
		model.addAttribute("pendingCount", pendingCount);
		model.addAttribute("offeredSkillDetails", offeredSkillDetails);
		model.addAttribute("wantedSkillDetails", wantedSkillDetails);
		model.addAttribute("receivedRequests", receivedRequests);
		model.addAttribute("chatSummaries", chatSummaries);

		return "dashboard";
	}

	@GetMapping("/profile")
	// http://localhost:8081/SkillSwap/user/profile
	public String profile(Model model, HttpSession session) {

		String email = (String) session.getAttribute("loggedInUser");

		if (email == null) {
			return "redirect:/user/login";
		}

		User user = userService.findByEmail(email);

		if (user.getUserDetails() == null) {
			user.setUserDetails(new UserDetails());
		}

		List<Skill> skills = skillService.findAll();

		List<SkillsOffered> offeredSkill = new ArrayList<>(user.getSkillsOffereds());
		List<SkillsWanted> wantedSkill = new ArrayList<>(user.getSkillsWanteds());

		while (offeredSkill.size() < 5) {
			offeredSkill.add(new SkillsOffered());

		}

		while (wantedSkill.size() < 5) {
			SkillsWanted empty = new SkillsWanted();
			empty.setUser(user);
			empty.setSkill(null);
			wantedSkill.add(empty);
		}

		model.addAttribute("user", user);
		model.addAttribute("skills", skills);
		model.addAttribute("offeredSkills", offeredSkill);
		model.addAttribute("wantedSkills", wantedSkill);
		return "profile";
	}

	@PostMapping("/profile/update")
	// http://localhost:8081/SkillSwap/user/profile/update
	public String updateProfile(@ModelAttribute("user") User user,
			@RequestParam("skillIds") List<Integer> skillIds,
			@RequestParam("skillLevels") List<String> skillLevels,
			@RequestParam("offeredSkillRowIds") List<Integer> offeredSkillRowIds,
			@RequestParam(value = "wantedSkillIds", required = false) List<Integer> wantedSkillIds,
			@RequestParam(value = "wantedSkillRowIds", required = false) List<String> wantedSkillRowIds,
			@RequestParam(value = "photoFile", required = false) MultipartFile file,
			HttpSession session) {

		String email = (String) session.getAttribute("loggedInUser");
		if (email == null)
			return "redirect:/user/login";

		userService.updateUserProfile(user, skillIds, skillLevels, file, email, offeredSkillRowIds, wantedSkillIds,
				wantedSkillRowIds);

		return "redirect:/user/profile";

	}

	@GetMapping("/photo/{id}")
	// http://localhost:8081/SkillSwap/user/photo/id
	public ResponseEntity<byte[]> getPhoto(@PathVariable int id) {

		User user = userService.getUserById(id);

		if (user == null || user.getUserDetails() == null || user.getUserDetails().getPhoto() == null) {
			return ResponseEntity.notFound().build();
		}

		byte[] photo = user.getUserDetails().getPhoto();
		String type = user.getUserDetails().getPhotoType();

		MediaType mediaType = (type != null)
				? MediaType.parseMediaType(type)
				: MediaType.IMAGE_JPEG;

		HttpHeaders headers = new HttpHeaders();
		headers.setContentType(mediaType);

		return new ResponseEntity<>(photo, headers, HttpStatus.OK);

	}

	@GetMapping("/sendRequests")
	// http://localhost:8081/SkillSwap/user/sendRequests
	public String sendRequest(HttpSession session,
			@RequestParam(value = "skillId", required = false) Integer skillId,
			Model model) {

		String email = (String) session.getAttribute("loggedInUser");

		if (email == null) {
			return "redirect:/user/login";
		}

		User sender = userService.findByEmail(email);

		List<SkillsWanted> skillsWanteds = new ArrayList<>(sender.getSkillsWanteds());
		model.addAttribute("wantedSkills", skillsWanteds);

		if (skillId != null) {
			Skill skill = skillService.searchById(skillId);
			List<User> usersWithSkill = userService.findUsersByOfferedSkill(skillId);
			List<CandidateRequestView> candidateViews = new ArrayList<>();

			for (User candidate : usersWithSkill) {
				if (candidate.getId() == sender.getId()) {
					continue;
				}

				String level = candidate.getSkillsOffereds().stream()
						.filter(so -> so.getSkill() != null && so.getSkill().getId().equals(skillId))
						.map(SkillsOffered::getLevel)
						.findFirst()
						.orElse("Not specified");

				Request latest = requestService.findLatestBetweenUsersAndSkill(sender.getId(), candidate.getId(),
						skillId);
				RequestStatus status = latest != null ? latest.getStatus() : null;
				Integer requestId = latest != null ? latest.getId() : null;

				Integer chatId = null;
				if (status == RequestStatus.ACCEPTED) {
					Chat chat = chatService.findByUsers(sender, candidate);
					if (chat != null) {
						chatId = chat.getId();
					}
				}

				candidateViews.add(new CandidateRequestView(candidate, level, status, requestId, chatId));
			}

			model.addAttribute("selectedSkill", skill);
			model.addAttribute("candidateRequests", candidateViews);
		}

		return "sendRequests";
	}

	@PostMapping("/sendRequestToUser")
	// http://localhost:8081/SkillSwap/user/sendRequestToUser
	public String sendRequestForUser(
			@RequestParam("receiverId") int reciverId,
			@RequestParam(value = "skillId", required = false) Integer skillId,
			HttpSession session,
			RedirectAttributes redirectAttributes) {
		String email = (String) session.getAttribute("loggedInUser");

		if (email == null)
			return "redirect:/user/login";

		User sender = userService.findByEmail(email);
		User reciver = userService.getUserById(reciverId);
		Skill skill = skillService.searchById(skillId);

		Notifications notification = new Notifications();
		notification.setSender(sender);
		notification.setReceiver(reciver);
		notification.setSkill(skill);

		Request request = new Request();
		request.setSender(sender);
		request.setReceiver(reciver);
		request.setStatus(RequestStatus.PENDING);
		request.setNotifications(notification);

		notification.addRequest(request);

		notificationService.saveNotification(notification);

		redirectAttributes.addFlashAttribute("successMessage", "The request has been sent successfully!");

		return "redirect:/user/sendRequests";
	}

	@PostMapping(value = "/skillrequest/send", consumes = MediaType.APPLICATION_JSON_VALUE, produces = MediaType.APPLICATION_JSON_VALUE)
	@ResponseBody
	public ResponseEntity<ApiResponse> sendRequestAjax(@RequestBody SendSkillRequestDto payload, HttpSession session) {
		String email = (String) session.getAttribute("loggedInUser");
		if (email == null) {
			return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
					.body(new ApiResponse(false, "Please sign in to send requests."));
		}

		if (payload.getSkillId() == null) {
			return ResponseEntity.badRequest().body(new ApiResponse(false, "Skill selection is required."));
		}

		User sender = userService.findByEmail(email);
		User receiver = userService.getUserById(payload.getReceiverId());
		if (receiver == null) {
			return ResponseEntity.status(HttpStatus.NOT_FOUND)
					.body(new ApiResponse(false, "The selected user could not be found."));
		}

		Request existing = requestService.findLatestBetweenUsersAndSkill(sender.getId(), receiver.getId(),
				payload.getSkillId());
		if (existing != null
				&& (existing.getStatus() == RequestStatus.PENDING || existing.getStatus() == RequestStatus.ACCEPTED)) {
			Map<String, Object> data = new HashMap<>();
			data.put("status", existing.getStatus().name());
			return ResponseEntity.status(HttpStatus.CONFLICT)
					.body(new ApiResponse(false, "You already have a "
							+ existing.getStatus().name().toLowerCase()
							+ " request with this user for the selected skill.", data));
		}

		Skill skill = skillService.searchById(payload.getSkillId());
		if (skill == null) {
			return ResponseEntity.status(HttpStatus.NOT_FOUND)
					.body(new ApiResponse(false, "Skill not found."));
		}

		Notifications notification = new Notifications();
		notification.setSender(sender);
		notification.setReceiver(receiver);
		notification.setSkill(skill);

		Request request = new Request();
		request.setSender(sender);
		request.setReceiver(receiver);
		request.setStatus(RequestStatus.PENDING);
		request.setNotifications(notification);

		notification.addRequest(request);
		notificationService.saveNotification(notification);

		Map<String, Object> data = new HashMap<>();
		data.put("status", request.getStatus().name());
		data.put("requestId", request.getId());

		return ResponseEntity.ok(new ApiResponse(true, "Request sent successfully.", data));
	}

	@GetMapping("/myRequests")
	// http://localhost:8081/SkillSwap/user/myRequests
	public String viewRequests(HttpSession session, Model model) {

		String email = (String) session.getAttribute("loggedInUser");
		if (email == null)
			return "redirect:/user/login";

		User sender = userService.findByEmail(email);

		List<Request> sentRequests = requestService.findBySender(sender.getId());
		Map<Integer, Integer> sentChatLookup = new HashMap<>();

		for (Request r : sentRequests) {
			if (r.getStatus() == RequestStatus.ACCEPTED) {
				Chat chat = chatService.findByUsers(r.getSender(), r.getReceiver());
				if (chat != null) {
					sentChatLookup.put(r.getId(), chat.getId());
				}
			}
		}

		model.addAttribute("sentRequests", sentRequests);
		model.addAttribute("sentChatLookup", sentChatLookup);

		return "viewRequests";
	}

	@GetMapping("/notifications")
	// http://localhost:8081/SkillSwap/user/motifications
	public String notifications(HttpSession session, Model model) {

		String email = (String) session.getAttribute("loggedInUser");
		if (email == null)
			return "redirect:/user/login";

		User user = userService.findByEmail(email);

		List<Request> receivedRequests = requestService.findByReceiver(user.getId());
		Map<Integer, Integer> chatLookup = new HashMap<>();
		for (Request req : receivedRequests) {
			if (req.getStatus() == RequestStatus.ACCEPTED) {
				Chat chat = chatService.findByUsers(req.getSender(), req.getReceiver());
				if (chat != null) {
					chatLookup.put(req.getId(), chat.getId());
				}
			}
		}

		model.addAttribute("receivedRequests", receivedRequests);
		model.addAttribute("chatLookup", chatLookup);
		return "notifications";
	}

	@PostMapping("/respondRequest")
	// http://localhost:8081/SkillSwap/user/respondRequest
	public String respondRequest(HttpSession session,
			@RequestParam("requestId") int requestId,
			@RequestParam("action") String button) {

		String email = (String) session.getAttribute("loggedInUser");
		if (email == null)
			return "redirect:/user/login";

		Request request = requestService.getRequestById(requestId);
		if (request == null) {
			return "redirect:/user/notifications";
		}

		if ("ACCEPT".equalsIgnoreCase(button)) {
			request.setStatus(RequestStatus.ACCEPTED);

			User sender = request.getSender();
			User receiver = request.getReceiver(); // iam

			Chat chat = chatService.findByUsers(sender, receiver);
			if (chat == null) {
				chat = new Chat();
				chat.setUserSender(sender);
				chat.setUserReceiver(receiver);
				chatService.saveChat(chat);
				chat = chatService.findByUsers(sender, receiver);
			}

		} else if ("REJECT".equalsIgnoreCase(button)) {
			request.setStatus(RequestStatus.REJECTED);
		}

		requestService.saveRequest(request);

		return "redirect:/user/notifications";
	}

	@PostMapping(value = "/skillrequest/accept", consumes = MediaType.APPLICATION_JSON_VALUE, produces = MediaType.APPLICATION_JSON_VALUE)
	@ResponseBody
	public ResponseEntity<ApiResponse> respondRequestAjax(@RequestBody RespondSkillRequestDto payload,
			HttpSession session) {
		String email = (String) session.getAttribute("loggedInUser");
		if (email == null) {
			return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
					.body(new ApiResponse(false, "Please sign in to manage requests."));
		}

		Request request = requestService.getRequestById(payload.getRequestId());
		if (request == null) {
			return ResponseEntity.status(HttpStatus.NOT_FOUND)
					.body(new ApiResponse(false, "Request not found."));
		}

		if (!email.equalsIgnoreCase(request.getReceiver().getEmail())) {
			return ResponseEntity.status(HttpStatus.FORBIDDEN)
					.body(new ApiResponse(false, "You cannot modify this request."));
		}

		if (request.getStatus() != RequestStatus.PENDING) {
			return ResponseEntity.status(HttpStatus.CONFLICT)
					.body(new ApiResponse(false, "This request has already been processed."));
		}

		String action = payload.getAction() != null ? payload.getAction().trim().toUpperCase() : "ACCEPT";
		switch (action) {
			case "ACCEPT":
				request.setStatus(RequestStatus.ACCEPTED);
				User sender = request.getSender();
				User receiver = request.getReceiver();
				Chat chat = chatService.findByUsers(sender, receiver);
				if (chat == null) {
					chat = new Chat();
					chat.setUserSender(sender);
					chat.setUserReceiver(receiver);
					chatService.saveChat(chat);
				}
				chat = chatService.findByUsers(sender, receiver);
				requestService.saveRequest(request);
				Map<String, Object> acceptData = new HashMap<>();
				acceptData.put("status", request.getStatus().name());
				acceptData.put("chatId", chat != null ? chat.getId() : null);
				return ResponseEntity.ok(new ApiResponse(true, "Request accepted. Chat opened.", acceptData));
			case "REJECT":
				request.setStatus(RequestStatus.REJECTED);
				requestService.saveRequest(request);
				Map<String, Object> rejectData = new HashMap<>();
				rejectData.put("status", request.getStatus().name());
				return ResponseEntity.ok(new ApiResponse(true, "Request rejected.", rejectData));
			default:
				return ResponseEntity.badRequest()
						.body(new ApiResponse(false, "Unsupported action."));
		}
	}

	@PostMapping(value = "/skillrequest/cancel", consumes = MediaType.APPLICATION_JSON_VALUE, produces = MediaType.APPLICATION_JSON_VALUE)
	@ResponseBody
	public ResponseEntity<ApiResponse> cancelRequestAjax(@RequestBody CancelSkillRequestDto payload,
			HttpSession session) {
		String email = (String) session.getAttribute("loggedInUser");
		if (email == null) {
			return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
					.body(new ApiResponse(false, "Please sign in to manage your requests."));
		}

		Request request = requestService.getRequestById(payload.getRequestId());
		if (request == null) {
			return ResponseEntity.status(HttpStatus.NOT_FOUND)
					.body(new ApiResponse(false, "Request not found."));
		}

		if (!email.equalsIgnoreCase(request.getSender().getEmail())) {
			return ResponseEntity.status(HttpStatus.FORBIDDEN)
					.body(new ApiResponse(false, "You can only cancel your own requests."));
		}

		if (request.getStatus() != RequestStatus.PENDING) {
			return ResponseEntity.status(HttpStatus.CONFLICT)
					.body(new ApiResponse(false, "Only pending requests can be cancelled."));
		}

		request.setStatus(RequestStatus.CANCELLED);
		requestService.saveRequest(request);

		Map<String, Object> data = new HashMap<>();
		data.put("status", request.getStatus().name());
		return ResponseEntity.ok(new ApiResponse(true, "Request cancelled.", data));
	}

	@GetMapping({ "/chats", "/chats/" })
	// http://localhost:8081/SkillSwap/user/chats
	public String myChats(HttpSession session, Model model) {
		String email = (String) session.getAttribute("loggedInUser");
		if (email == null)
			return "redirect:/user/login";

		User currentUser = userService.findByEmail(email);

		List<Chat> chats = chatService.getAllChatsByIdForUser(currentUser.getId());

		model.addAttribute("chats", chats);
		model.addAttribute("currentUser", currentUser);

		return "chats";
	}

	@GetMapping("/chats/{id}")
	// http://localhost:8081/SkillSwap/user/chats/id
	public String openChat(
			@PathVariable int id,
			HttpSession session,
			Model model) {
		String email = (String) session.getAttribute("loggedInUser");
		if (email == null)
			return "redirect:/user/login";

		Chat chat = chatService.getChatById(id);

		if (chat == null) {
			return "redirect:/user/chats";
		}

		model.addAttribute("chat", chat);
		model.addAttribute("messages", chat.getMessages());

		User currentUser = userService.findByEmail(email);
		model.addAttribute("currentUser", currentUser);

		return "messages";
	}

	@PostMapping("/chats/{id}/send")
	// http://localhost:8081/SkillSwap/user/chats/id/send
	public String sendMessage(@PathVariable int id,
			@RequestParam("content") String content,
			HttpSession session) {
		String email = (String) session.getAttribute("loggedInUser");
		if (email == null)
			return "redirect:/user/login";

		User sender = userService.findByEmail(email);

		Chat chat = chatService.getChatById(id);
		if (chat == null || !isParticipant(sender, chat))
			return "redirect:/user/chats";

		Message message = persistChatMessage(chat, sender, content);
		if (message == null) {
			return "redirect:/user/chats/" + id;
		}

		return "redirect:/user/chats/" + id;

	}

	@GetMapping(value = "/chats/{id}/messages", produces = MediaType.APPLICATION_JSON_VALUE)
	@ResponseBody
	public ResponseEntity<Map<String, Object>> loadChatMessages(
			@PathVariable int id,
			@RequestParam(name = "after", required = false) Integer after,
			HttpSession session) {
		String email = (String) session.getAttribute("loggedInUser");
		if (email == null) {
			return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
					.body(Map.of("message", "Please sign in to continue."));
		}

		User currentUser = userService.findByEmail(email);
		Chat chat = chatService.getChatById(id);
		if (chat == null || !isParticipant(currentUser, chat)) {
			return ResponseEntity.status(HttpStatus.NOT_FOUND)
					.body(Map.of("message", "Chat not found."));
		}

		int threshold = after != null ? after : 0;
		List<Message> messages = messageService.getMessagesForChat(chat.getId());
		List<ChatMessageDto> payload = messages.stream()
				.filter(msg -> msg.getId() > threshold)
				.sorted(Comparator.comparingInt(Message::getId))
				.map(msg -> toChatMessageDto(msg, chat))
				.collect(Collectors.toList());

		return ResponseEntity.ok(Map.of("messages", payload));
	}

	@PostMapping(value = "/chats/{id}/messages", consumes = MediaType.APPLICATION_JSON_VALUE, produces = MediaType.APPLICATION_JSON_VALUE)
	@ResponseBody
	public ResponseEntity<Map<String, Object>> sendChatMessage(
			@PathVariable int id,
			@RequestBody SendChatMessageRequest payload,
			HttpSession session) {
		String email = (String) session.getAttribute("loggedInUser");
		if (email == null) {
			return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
					.body(Map.of("message", "Please sign in to continue."));
		}

		User sender = userService.findByEmail(email);
		Chat chat = chatService.getChatById(id);
		if (chat == null || !isParticipant(sender, chat)) {
			return ResponseEntity.status(HttpStatus.NOT_FOUND)
					.body(Map.of("message", "Chat not found."));
		}

		String content = payload != null ? payload.getMessageText() : null;
		if (content == null || content.trim().isEmpty()) {
			return ResponseEntity.badRequest().body(Map.of("message", "Message cannot be empty."));
		}

		Message saved = persistChatMessage(chat, sender, content);
		if (saved == null) {
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Map.of("message", "Unable to send message."));
		}

		return ResponseEntity.ok(Map.of("message", toChatMessageDto(saved, chat)));
	}

	@GetMapping("/delete")
	// http://localhost:8081/SkillSwap/user/delete
	public String deleteUser(HttpSession session) {
		String email = (String) session.getAttribute("loggedInUser");

		if (email != null) {
			User user = userService.findByEmail(email);
			if (user != null) {
				userService.removeUserById(user.getId());
				session.invalidate();
			}

		}
		return "redirect:/user/home";
	}

	@GetMapping("/logout")
	// http://localhost:8081/SkillSwap/user/logout
	public String logOut(HttpSession session) {
		session.invalidate();
		return "redirect:/user/home";
	}

	private boolean isParticipant(User user, Chat chat) {
		if (user == null || chat == null) {
			return false;
		}
		return (chat.getUserSender() != null && chat.getUserSender().getId() == user.getId())
				|| (chat.getUserReceiver() != null && chat.getUserReceiver().getId() == user.getId());
	}

	private Message persistChatMessage(Chat chat, User sender, String rawContent) {
		if (chat == null || sender == null) {
			return null;
		}
		String content = rawContent != null ? rawContent.trim() : "";
		if (content.isEmpty()) {
			return null;
		}

		User receiver = resolveCounterpart(chat, sender);
		Message message = new Message();
		message.setChat(chat);
		message.setSender(sender);
		message.setReceiver(receiver);
		message.setMessageText(content);
		message.setTimestamp(LocalDateTime.now());

		return messageService.saveMessage(message);
	}

	private User resolveCounterpart(Chat chat, User participant) {
		if (chat == null) {
			return null;
		}
		if (participant != null) {
			if (chat.getUserSender() != null && chat.getUserSender().getId() == participant.getId()) {
				return chat.getUserReceiver();
			}
			if (chat.getUserReceiver() != null && chat.getUserReceiver().getId() == participant.getId()) {
				return chat.getUserSender();
			}
		}
		return chat.getUserSender() != null ? chat.getUserSender() : chat.getUserReceiver();
	}

	private ChatMessageDto toChatMessageDto(Message message, Chat chat) {
		if (message == null) {
			return new ChatMessageDto();
		}
		User sender = message.getSender();
		User displayUser = sender != null ? sender : resolveCounterpart(chat, null);
		int senderId = displayUser != null ? displayUser.getId() : 0;
		String timestamp = message.getTimestamp() != null
				? message.getTimestamp().format(CHAT_MESSAGE_TIME_FORMATTER)
				: LocalDateTime.now().format(CHAT_MESSAGE_TIME_FORMATTER);
		String senderName = resolveDisplayName(displayUser);

		ChatMessageDto dto = new ChatMessageDto();
		dto.setId(message.getId());
		dto.setSenderId(senderId);
		dto.setSenderName(senderName);
		dto.setMessageText(message.getMessageText());
		dto.setTimestamp(timestamp);
		return dto;
	}

	private String resolveDisplayName(User user) {
		if (user == null) {
			return "Participant";
		}
		String first = user.getFirstName() != null ? user.getFirstName().trim() : "";
		String last = user.getLastName() != null ? user.getLastName().trim() : "";
		String combined = (first + " " + last).trim();
		if (combined.isEmpty()) {
			return user.getEmail() != null ? user.getEmail() : "Participant";
		}
		return combined;
	}

}
