(() => {
	const root = document.querySelector('[data-chat-shell]');
	if (!root) {
		return;
	}

	const contextPath = root.dataset.contextPath || '';
	const chatId = root.dataset.chatId;
	const list = root.querySelector('[data-message-list]');
	const form = root.querySelector('[data-message-form]');
	const input = root.querySelector('[data-message-input]');
	const sendButton = root.querySelector('[data-send-button]');
	const fileButton = root.querySelector('[data-file-button]');
	const fileInput = root.querySelector('[data-file-input]');
	const emojiButton = root.querySelector('[data-emoji-button]');
	const emojiPanel = root.querySelector('[data-emoji-panel]');
	const emojiButtons = emojiPanel ? emojiPanel.querySelectorAll('[data-emoji]') : [];

	let lastMessageId = Number.parseInt(root.dataset.lastMessageId || '0', 10) || 0;
	const currentUserId = Number.parseInt(root.dataset.currentUserId || '0', 10) || 0;
	let pollingTimer = null;

	function buildMessageRow(dto) {
		const senderId = Number.parseInt(dto.senderId, 10) || 0;
		const isSelf = senderId === currentUserId;
		const wrapper = document.createElement('div');
		wrapper.className = `message-row ${isSelf ? 'self' : ''}`.trim();

		const bubble = document.createElement('div');
		bubble.className = 'message-bubble';
		bubble.textContent = dto.messageText || '';

		const meta = document.createElement('span');
		meta.className = 'message-meta';
		const author = isSelf ? 'You' : dto.senderName || 'Partner';
		meta.textContent = `${author} - ${dto.timestamp || ''}`.trim();

		wrapper.appendChild(bubble);
		wrapper.appendChild(meta);
		return wrapper;
	}

	function scrollToBottom() {
		if (!list) {
			return;
		}
		list.scrollTop = list.scrollHeight;
	}

	function appendMessages(messages) {
		if (!Array.isArray(messages) || !messages.length || !list) {
			return;
		}
		messages.forEach((message) => {
			const identifier = Number.parseInt(message.id, 10) || 0;
			if (identifier && identifier <= lastMessageId) {
				return;
			}
			const row = buildMessageRow(message);
			lastMessageId = Math.max(lastMessageId, identifier);
			list.appendChild(row);
		});
		scrollToBottom();
	}

	async function fetchMessages() {
		const url = `${contextPath}/user/chats/${chatId}/messages`;
		const query = lastMessageId ? `?after=${encodeURIComponent(lastMessageId)}` : '';
		try {
			const response = await window.fetch(`${url}${query}`, {
				method: 'GET',
				headers: { 'Accept': 'application/json' },
				credentials: 'same-origin'
			});
			if (response.status === 401) {
				window.SkillSwap?.showToast({ type: 'error', title: 'Session expired', message: 'Please sign in again.' });
				window.location.href = `${contextPath}/user/login`;
				return;
			}
			if (!response.ok) {
				throw new Error(`Unable to load messages (${response.status})`);
			}
			const payload = await response.json();
			appendMessages(payload.messages || []);
		} catch (error) {
			window.SkillSwap?.showToast({ type: 'error', title: 'Chat sync failed', message: error.message });
		}
	}

	async function sendMessage() {
		const messageText = input.value.trim();
		if (!messageText) {
			window.SkillSwap?.showToast({ type: 'info', title: 'Nothing to send', message: 'Type a message first.' });
			return;
		}

		const url = `${contextPath}/user/chats/${chatId}/messages`;
		const task = async () => {
			const response = await window.fetch(url, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
					'Accept': 'application/json'
				},
				credentials: 'same-origin',
				body: JSON.stringify({ messageText })
			});
			if (response.status === 401) {
				window.SkillSwap?.showToast({ type: 'error', title: 'Session expired', message: 'Please sign in again.' });
				window.location.href = `${contextPath}/user/login`;
				return;
			}
			if (!response.ok) {
				const payload = await response.json().catch(() => ({}));
				const reason = payload.message || 'Message could not be sent.';
				throw new Error(reason);
			}
			const data = await response.json();
			if (data && data.message) {
				appendMessages([data.message]);
			}
			input.value = '';
		};

		const runner = window.SkillSwap?.withSpinner
			? window.SkillSwap.withSpinner(sendButton, 'Sending...', task)
			: task();

		return runner?.catch((error) => {
			window.SkillSwap?.showToast({ type: 'error', title: 'Message failed', message: error.message });
		});
	}

	function beginPolling() {
		window.clearInterval(pollingTimer);
		pollingTimer = window.setInterval(fetchMessages, 4500);
	}

	function handleFormSubmit(event) {
		event.preventDefault();
		sendMessage();
	}

	function handleEmojiToggle() {
		if (!emojiPanel) {
			return;
		}
		emojiPanel.hidden = !emojiPanel.hidden;
	}

	function handleEmojiClick(event) {
		if (!(event instanceof Event)) {
			return;
		}
		const target = event.currentTarget;
		const symbol = target?.dataset?.emoji;
		if (!symbol || !input) {
			return;
		}
		input.value = `${input.value}${symbol}`;
		input.focus();
	}

	function handleFileButton() {
		fileInput?.click();
	}

	document.addEventListener('click', (event) => {
		if (!emojiPanel || emojiPanel.hidden) {
			return;
		}
		const isInsidePanel = emojiPanel.contains(event.target);
		const isToggle = emojiButton ? emojiButton.contains(event.target) : false;
		if (isInsidePanel || isToggle) {
			return;
		}
		emojiPanel.hidden = true;
	});

	form?.addEventListener('submit', handleFormSubmit);
	emojiButton?.addEventListener('click', (event) => {
		event.preventDefault();
		handleEmojiToggle();
	});
	fileButton?.addEventListener('click', (event) => {
		event.preventDefault();
		handleFileButton();
	});
	emojiButtons.forEach((button) => button.addEventListener('click', handleEmojiClick));
	input?.addEventListener('keydown', (event) => {
		if (event.key === 'Enter' && !event.shiftKey) {
			event.preventDefault();
			sendMessage();
		}
	});

	fetchMessages().then(scrollToBottom);
	beginPolling();
	window.addEventListener('visibilitychange', () => {
		if (document.visibilityState === 'visible') {
			fetchMessages();
			beginPolling();
		} else {
			window.clearInterval(pollingTimer);
		}
	});
})();
