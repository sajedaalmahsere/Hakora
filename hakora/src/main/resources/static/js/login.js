/* Login page behaviour: client-side validation, show/hide password, loading state. */
(function () {
  const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

  const ERROR_INPUT  = ['border-red-400', 'bg-red-50', 'focus:ring-red-200'];
  const NORMAL_INPUT = ['border-transparent', 'bg-brand-50', 'focus:ring-brand-200'];

  document.addEventListener('DOMContentLoaded', () => {
    const form      = document.getElementById('loginForm');
    const email     = document.getElementById('email');
    const password  = document.getElementById('password');
    const toggleBtn = document.getElementById('togglePassword');
    const eyeOpen   = document.getElementById('eyeOpen');
    const eyeClosed = document.getElementById('eyeClosed');
    const submitBtn = document.getElementById('submitBtn');
    const submitTxt = document.getElementById('submitText');
    const spinner   = document.getElementById('submitSpinner');

    // Which error key is currently shown per field (so it can be re-translated).
    const activeErrors = { email: null, password: null };

    /* ---------- helpers ---------- */
    function showError(input, key) {
      const box = document.getElementById(input.id + 'Error');
      activeErrors[input.id] = key;
      box.querySelector('[data-msg]').textContent = Hakora.t(key);
      box.classList.remove('hidden');
      box.classList.add('flex');
      input.classList.remove(...NORMAL_INPUT);
      input.classList.add(...ERROR_INPUT);
      input.setAttribute('aria-invalid', 'true');
    }

    function clearError(input) {
      const box = document.getElementById(input.id + 'Error');
      activeErrors[input.id] = null;
      box.classList.add('hidden');
      box.classList.remove('flex');
      input.classList.remove(...ERROR_INPUT);
      input.classList.add(...NORMAL_INPUT);
      input.removeAttribute('aria-invalid');
    }

    function validateEmail() {
      const v = email.value.trim();
      if (!v) return showError(email, 'err.emailRequired'), false;
      if (!EMAIL_RE.test(v)) return showError(email, 'err.emailInvalid'), false;
      clearError(email);
      return true;
    }

    function validatePassword() {
      if (!password.value) return showError(password, 'err.passwordRequired'), false;
      clearError(password);
      return true;
    }

    function setLoading(on) {
      submitBtn.disabled = on;
      spinner.classList.toggle('hidden', !on);
      submitTxt.dataset.i18n = on ? 'login.loading' : 'login.submit';
      submitTxt.textContent = Hakora.t(submitTxt.dataset.i18n);
    }

    /* ---------- events ---------- */
    email.addEventListener('blur', () => { if (email.value) validateEmail(); });
    email.addEventListener('input', () => { if (activeErrors.email) validateEmail(); });
    password.addEventListener('input', () => { if (activeErrors.password) validatePassword(); });

    toggleBtn.addEventListener('click', () => {
      const show = password.type === 'password';
      password.type = show ? 'text' : 'password';
      eyeOpen.classList.toggle('hidden', show);
      eyeClosed.classList.toggle('hidden', !show);
      toggleBtn.dataset.i18nAria = show ? 'login.hidePassword' : 'login.showPassword';
      toggleBtn.setAttribute('aria-label', Hakora.t(toggleBtn.dataset.i18nAria));
    });

    form.addEventListener('submit', (e) => {
      const ok = [validateEmail(), validatePassword()].every(Boolean);
      if (!ok) {
        e.preventDefault();
        form.querySelector('[aria-invalid="true"]')?.focus();
        return;
      }
      setLoading(true); // the browser now submits the form to the server
    });

    // Re-translate visible error messages when the language changes.
    document.addEventListener('hakora:langchange', () => {
      if (activeErrors.email) showError(email, activeErrors.email);
      if (activeErrors.password) showError(password, activeErrors.password);
    });

    // If the user comes back with the browser "Back" button, reset the button.
    window.addEventListener('pageshow', () => setLoading(false));
  });
})();
