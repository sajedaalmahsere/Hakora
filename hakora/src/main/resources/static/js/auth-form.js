/* Shared form helpers for the login / register pages.
 *
 * Markup conventions (rendered by WEB-INF/tags/field.tag):
 *   <input id="x" class="hk-input ...">
 *   <p id="xError"><span data-msg></span></p>   error message box
 *   <p id="xHelp">                               optional hint (hidden while an error shows)
 *   <button data-toggle-password="x">            show / hide password button
 *
 * Error messages are i18n keys, so they re-translate automatically when the language changes.
 */
window.HakoraForm = (function () {
  const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

  // Only colours: the red border and the focus outline come from .hk-input[aria-invalid="true"] in hakoura.css
  const ERROR_INPUT  = ['border-danger', 'bg-danger/5'];
  const NORMAL_INPUT = ['border-line-strong', 'bg-white'];

  function toggleBox(id, show) {
    const el = document.getElementById(id);
    if (!el) return;
    el.classList.toggle('hidden', !show);
    if (id.endsWith('Error')) el.classList.toggle('flex', show);
  }

  /** Show an error under `el` (input, checkbox or fieldset). Returns false (handy in validators). */
  function showError(el, key) {
    const msg = document.getElementById(el.id + 'Error').querySelector('[data-msg]');
    msg.dataset.i18n = key;
    msg.textContent = Hakora.t(key);
    toggleBox(el.id + 'Error', true);
    toggleBox(el.id + 'Help', false);
    if (el.classList.contains('hk-input')) {
      el.classList.remove(...NORMAL_INPUT);
      el.classList.add(...ERROR_INPUT);
    }
    el.setAttribute('aria-invalid', 'true');
    return false;
  }

  /** Remove the error from `el`. Returns true. */
  function clearError(el) {
    const msg = document.getElementById(el.id + 'Error').querySelector('[data-msg]');
    delete msg.dataset.i18n;
    msg.textContent = '';
    toggleBox(el.id + 'Error', false);
    toggleBox(el.id + 'Help', true);
    if (el.classList.contains('hk-input')) {
      el.classList.remove(...ERROR_INPUT);
      el.classList.add(...NORMAL_INPUT);
    }
    el.removeAttribute('aria-invalid');
    return true;
  }

  function hasError(el) {
    return el.getAttribute('aria-invalid') === 'true';
  }

  /** Validate on blur (if something was typed) and re-validate while typing once an error is shown. */
  function live(input, validate) {
    input.addEventListener('blur', () => { if (input.value) validate(); });
    input.addEventListener('input', () => { if (hasError(input)) validate(); });
  }

  /** Run every validator (no short-circuit, so all errors show). Returns true when all pass. */
  function validateAll(validators) {
    return validators.map((fn) => fn()).every(Boolean);
  }

  function focusFirstError(form) {
    const first = form.querySelector('[aria-invalid="true"]');
    if (!first) return;
    const target = first.tagName === 'FIELDSET' ? first.querySelector('input') : first;
    target && target.focus();
  }

  /** Swap a <hk:submit> button between normal and loading state. */
  function setLoading(btn, on) {
    const text = btn.querySelector('[data-btn-text]');
    btn.disabled = on;
    btn.querySelector('.spinner').classList.toggle('hidden', !on);
    text.dataset.i18n = on ? btn.dataset.loadingKey : btn.dataset.idleKey;
    text.textContent = Hakora.t(text.dataset.i18n);
  }

  function bindPasswordToggles() {
    document.querySelectorAll('[data-toggle-password]').forEach((btn) => {
      const input = document.getElementById(btn.dataset.togglePassword);
      btn.addEventListener('click', () => {
        const show = input.type === 'password';
        input.type = show ? 'text' : 'password';
        btn.querySelector('.eye-open').classList.toggle('hidden', show);
        btn.querySelector('.eye-closed').classList.toggle('hidden', !show);
        btn.dataset.i18nAria = show ? 'form.hidePassword' : 'form.showPassword';
        btn.setAttribute('aria-label', Hakora.t(btn.dataset.i18nAria));
      });
    });
  }

  /** Common setup for an auth form: password toggles, loading state, "Back" button reset. */
  function setup(form, validators) {
    const submitBtn = form.querySelector('button[type="submit"]');
    bindPasswordToggles();
    form.addEventListener('submit', (e) => {
      if (!validateAll(validators)) {
        e.preventDefault();
        focusFirstError(form);
        return;
      }
      setLoading(submitBtn, true); // the browser now submits the form to the server
    });
    window.addEventListener('pageshow', () => setLoading(submitBtn, false));
  }

  return { EMAIL_RE, showError, clearError, hasError, live, setup, setLoading };
})();
