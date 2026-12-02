/**
 * Reusable Prototype Interactivity Script
 * Shared controls across components/index.html and screens/<role>/*.html:
 * - Active navigation highlighting (no runtime #role-switcher)
 * - 5-State Matrix pill switcher ([data-state-trigger])
 * - Accessible CMP-04 custom select popover (.select-popover)
 * - Form guardrail validation (anti-disabled pristine + inline focus)
 * - Toast notifications with Undo support & persistent error toasts
 * - Accessible modal dialogs
 */

document.addEventListener('DOMContentLoaded', () => {
  initActiveNav();
  initStateSwitcher();
  initSelectPopovers();
  initFormGuardrails();
});

function initActiveNav() {
  const currentPath = window.location.pathname;
  const currentFile = currentPath.substring(currentPath.lastIndexOf('/') + 1) || 'index.html';

  document.querySelectorAll('.sidebar-link, .nav-link').forEach((link) => {
    const href = link.getAttribute('href');
    if (href && (href === currentFile || href.endsWith('/' + currentFile))) {
      link.classList.add('active');
      link.setAttribute('aria-current', 'page');
    } else {
      link.classList.remove('active');
      link.removeAttribute('aria-current');
    }
  });
}

function initStateSwitcher() {
  const triggers = document.querySelectorAll('[data-state-trigger]');
  if (!triggers.length) return;

  triggers.forEach((btn) => {
    btn.addEventListener('click', () => {
      const targetState = btn.getAttribute('data-state-trigger');
      triggers.forEach((b) => {
        b.setAttribute('aria-pressed', b === btn ? 'true' : 'false');
      });

      document.querySelectorAll('[data-state-panel]').forEach((panel) => {
        panel.classList.toggle('active', panel.getAttribute('data-state-panel') === targetState);
      });
    });
  });
}

function initSelectPopovers() {
  document.querySelectorAll('.select-popover').forEach((wrapper) => {
    const trigger = wrapper.querySelector('.select-trigger');
    const menu = wrapper.querySelector('.select-menu');
    const valueEl = wrapper.querySelector('[data-select-value]');
    if (!trigger || !menu) return;

    trigger.addEventListener('click', (e) => {
      e.stopPropagation();
      const isOpen = menu.classList.contains('open');
      closeAllPopovers();
      if (!isOpen) {
        menu.classList.add('open');
        trigger.setAttribute('aria-expanded', 'true');
      }
    });

    menu.querySelectorAll('.select-option').forEach((opt) => {
      opt.addEventListener('click', () => {
        if (valueEl) valueEl.textContent = opt.textContent.trim();
        trigger.setAttribute('data-selected', opt.getAttribute('data-value') || opt.textContent.trim());
        closeAllPopovers();
      });
    });
  });

  document.addEventListener('click', closeAllPopovers);
}

function closeAllPopovers() {
  document.querySelectorAll('.select-menu.open').forEach((menu) => menu.classList.remove('open'));
  document.querySelectorAll('.select-trigger[aria-expanded="true"]').forEach((t) => t.setAttribute('aria-expanded', 'false'));
}

function initFormGuardrails() {
  document.querySelectorAll('form[data-guardrail]').forEach((form) => {
    form.addEventListener('submit', (e) => {
      e.preventDefault();
      let firstInvalid = null;

      form.querySelectorAll('[data-required]').forEach((field) => {
        const errId = field.getAttribute('aria-describedby');
        const errEl = errId ? document.getElementById(errId) : null;
        if (!field.value.trim()) {
          field.classList.add('input-invalid');
          if (errEl) errEl.textContent = field.getAttribute('data-error-msg') || 'Wajib diisi sebelum melanjutkan.';
          if (!firstInvalid) firstInvalid = field;
        } else {
          field.classList.remove('input-invalid');
          if (errEl) errEl.textContent = '';
        }
      });

      if (firstInvalid) {
        firstInvalid.focus();
        return;
      }

      const submitBtn = form.querySelector('button[type="submit"]');
      if (!submitBtn || submitBtn.disabled) return;
      const original = submitBtn.innerHTML;
      submitBtn.disabled = true;
      submitBtn.textContent = 'Menyimpan...';

      setTimeout(() => {
        submitBtn.disabled = false;
        submitBtn.innerHTML = original;
        showToast(form.getAttribute('data-success-msg') || 'Perubahan disimpan.', 'success');
      }, 650);
    });
  });
}

window.showToast = function showToast(message, type = 'info', options = {}) {
  let container = document.getElementById('toast-container');
  if (!container) {
    container = document.createElement('div');
    container.id = 'toast-container';
    container.className = 'toast-container';
    container.setAttribute('aria-live', 'polite');
    document.body.appendChild(container);
  }

  const toast = document.createElement('div');
  toast.className = `toast toast-${type}`;

  const text = document.createElement('span');
  text.textContent = message;
  toast.appendChild(text);

  const actions = document.createElement('div');
  actions.className = 'flex-row';

  if (options.undoLabel && typeof options.onUndo === 'function') {
    const undoBtn = document.createElement('button');
    undoBtn.type = 'button';
    undoBtn.className = 'btn btn-outline btn-sm';
    undoBtn.textContent = options.undoLabel;
    undoBtn.addEventListener('click', () => {
      options.onUndo();
      toast.remove();
    });
    actions.appendChild(undoBtn);
  }

  const closeBtn = document.createElement('button');
  closeBtn.type = 'button';
  closeBtn.className = 'btn btn-ghost btn-sm';
  closeBtn.textContent = 'Tutup';
  closeBtn.addEventListener('click', () => toast.remove());
  actions.appendChild(closeBtn);

  toast.appendChild(actions);
  container.appendChild(toast);

  if (type !== 'destructive' && type !== 'error') {
    setTimeout(() => {
      if (toast.isConnected) toast.remove();
    }, 5500);
  }
};

window.openModal = function openModal(modalId) {
  const modal = document.getElementById(modalId);
  if (!modal) return;
  modal.classList.add('active');
  document.body.classList.add('modal-open');
};

window.closeModal = function closeModal(modalId) {
  const modal = document.getElementById(modalId);
  if (!modal) return;
  modal.classList.remove('active');
  document.body.classList.remove('modal-open');
};

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    closeAllPopovers();
    document.querySelectorAll('.modal-backdrop.active').forEach((m) => m.classList.remove('active'));
    document.body.classList.remove('modal-open');
  }
});
