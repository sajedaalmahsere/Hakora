/* Login page: client-side validation (helpers live in auth-form.js). */
document.addEventListener('DOMContentLoaded', () => {
  const F = HakoraForm;
  const form     = document.getElementById('loginForm');
  const email    = document.getElementById('email');
  const password = document.getElementById('password');

  function validateEmail() {
    const v = email.value.trim();
    if (!v) return F.showError(email, 'err.emailRequired');
    if (!F.EMAIL_RE.test(v)) return F.showError(email, 'err.emailInvalid');
    return F.clearError(email);
  }

  function validatePassword() {
    if (!password.value) return F.showError(password, 'err.passwordRequired');
    return F.clearError(password);
  }

  F.live(email, validateEmail);
  F.live(password, validatePassword);
  F.setup(form, [validateEmail, validatePassword]);
});
