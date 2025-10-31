(() => {
	const existing = window.SkillSwap || {};
	const toastQueue = [];
	let toastContainer = null;

	function ensureToastContainer() {
		if (toastContainer) {
			return toastContainer;
		}
		toastContainer = document.createElement('div');
		toastContainer.className = 'toast-container';
		toastContainer.style.position = 'fixed';
		toastContainer.style.zIndex = '1055';
		toastContainer.style.bottom = '1.5rem';
		toastContainer.style.right = '1.5rem';
		toastContainer.style.display = 'flex';
		toastContainer.style.flexDirection = 'column';
		toastContainer.style.gap = '0.75rem';
		document.body.appendChild(toastContainer);
		return toastContainer;
	}

	function showToast({ title, message, type = 'info', duration = 3500 } = {}) {
		const container = ensureToastContainer();
		const toast = document.createElement('div');
		toast.className = `app-toast app-toast--${type}`;
		toast.style.minWidth = '240px';
		toast.style.maxWidth = '320px';
		toast.style.padding = '0.75rem 1rem';
		toast.style.borderRadius = '0.75rem';
		toast.style.boxShadow = '0 10px 25px rgba(15, 23, 42, 0.18)';
		toast.style.backgroundColor = '#1f2937';
		toast.style.color = '#f9fafb';
		toast.style.opacity = '0';
		toast.style.transform = 'translateY(10px)';
		toast.style.transition = 'opacity 150ms ease, transform 150ms ease';

		const heading = document.createElement('strong');
		heading.style.display = 'block';
		heading.style.fontSize = '0.95rem';
		heading.style.marginBottom = '0.35rem';
		heading.textContent = title || (type === 'error' ? 'Something went wrong' : 'Heads up');

		const body = document.createElement('span');
		body.style.fontSize = '0.85rem';
		body.textContent = message || 'Please try again.';

		toast.appendChild(heading);
		toast.appendChild(body);
		container.appendChild(toast);

		window.requestAnimationFrame(() => {
			toast.style.opacity = '1';
			toast.style.transform = 'translateY(0)';
		});

		const timeoutId = window.setTimeout(() => dismissToast(toast), duration);
		toast.addEventListener('mouseenter', () => window.clearTimeout(timeoutId));
		toast.addEventListener('mouseleave', () => dismissToast(toast, 1200));
		toastQueue.push(toast);
	}

	function dismissToast(toast, delay = 0) {
		if (!toast) {
			return;
		}
		window.setTimeout(() => {
			toast.style.opacity = '0';
			toast.style.transform = 'translateY(10px)';
			toast.addEventListener('transitionend', () => {
				toast.remove();
				const index = toastQueue.indexOf(toast);
				if (index >= 0) {
					toastQueue.splice(index, 1);
				}
				if (!toastQueue.length && toastContainer) {
					toastContainer.remove();
					toastContainer = null;
				}
			}, { once: true });
		}, delay);
	}

	function withSpinner(element, label, task) {
		const target = element || null;
		const previousLabel = target ? target.innerHTML : null;
		if (target) {
			target.disabled = true;
			target.dataset.originalLabel = previousLabel;
			target.innerHTML = label || 'Working…';
		}

		const promise = typeof task === 'function' ? Promise.resolve().then(task) : Promise.resolve();

		return promise.finally(() => {
			if (target) {
				target.disabled = false;
				target.innerHTML = target.dataset.originalLabel || previousLabel || 'Submit';
				delete target.dataset.originalLabel;
			}
		});
	}

	function setupThemeToggle() {
		const toggles = document.querySelectorAll('[data-theme-toggle]');
		if (!toggles.length) {
			return;
		}
		const root = document.documentElement;
		const preferred = localStorage.getItem('skillswap-theme');
		if (preferred) {
			root.setAttribute('data-theme', preferred);
		}
		toggles.forEach((toggle) => {
			toggle.addEventListener('click', () => {
				const current = root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
				root.setAttribute('data-theme', current);
				localStorage.setItem('skillswap-theme', current);
			});
		});
	}

	window.SkillSwap = Object.assign({}, existing, {
		showToast,
		withSpinner
	});

	if (document.readyState === 'loading') {
		document.addEventListener('DOMContentLoaded', setupThemeToggle);
	} else {
		setupThemeToggle();
	}
})();
