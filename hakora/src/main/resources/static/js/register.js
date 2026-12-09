/* Register page: account type switch + client-side validation (helpers live in auth-form.js). */
document.addEventListener('DOMContentLoaded', () => {
  const F = HakoraForm;
  const $ = (id) => document.getElementById(id);

  const form       = $('registerForm');
  const fullName   = $('fullName');
  const email      = $('email');
  const phone      = $('phone');
  const password   = $('password');
  const confirm    = $('confirmPassword');
  const terms      = $('terms');
  const sellerBox  = $('sellerType');                       // <fieldset> with the seller options
  const sellerRadios = sellerBox.querySelectorAll('input[name="sellerType"]');

  /* ---------- Buyer / Seller switch ---------- */
  const isSeller = () => form.querySelector('input[name="role"]:checked')?.value === 'SELLER';

  function syncSellerBox() {
    const on = isSeller();
    sellerBox.classList.toggle('hidden', !on);
    // Disabled inputs are not sent, so a buyer never submits a sellerType.
    sellerRadios.forEach((r) => { r.disabled = !on; });
    if (!on) F.clearError(sellerBox);
  }

  form.querySelectorAll('input[name="role"]').forEach((r) => r.addEventListener('change', syncSellerBox));
  sellerRadios.forEach((r) => r.addEventListener('change', () => F.clearError(sellerBox)));
  syncSellerBox();

  /* ---------- Validators (each returns true when valid) ---------- */
  function vSellerType() {
    if (isSeller() && ![...sellerRadios].some((r) => r.checked)) return F.showError(sellerBox, 'err.sellerTypeRequired');
    return F.clearError(sellerBox);
  }

  function vFullName() {
    if (fullName.value.trim().length < 3) return F.showError(fullName, 'err.nameRequired');
    return F.clearError(fullName);
  }

  function vEmail() {
    const v = email.value.trim();
    if (!v) return F.showError(email, 'err.emailRequired');
    if (!F.EMAIL_RE.test(v)) return F.showError(email, 'err.emailInvalid');
    return F.clearError(email);
  }

  function vPhone() {
    const digits = phone.value.replace(/\D/g, '');
    if (!digits) return F.showError(phone, 'err.phoneRequired');
    if (digits.length < 9 || digits.length > 15) return F.showError(phone, 'err.phoneInvalid');
    return F.clearError(phone);
  }

  function vPassword() {
    if (!password.value) return F.showError(password, 'err.passwordRequired');
    if (password.value.length < 8) return F.showError(password, 'err.passwordShort');
    return F.clearError(password);
  }

  function vConfirm() {
    if (!confirm.value) return F.showError(confirm, 'err.confirmRequired');
    if (confirm.value !== password.value) return F.showError(confirm, 'err.passwordMismatch');
    return F.clearError(confirm);
  }

  function vTerms() {
    if (!terms.checked) return F.showError(terms, 'err.termsRequired');
    return F.clearError(terms);
  }

  /* ---------- Live feedback ---------- */
  F.live(fullName, vFullName);
  F.live(email, vEmail);
  F.live(phone, vPhone);
  F.live(password, vPassword);
  F.live(confirm, vConfirm);
  // Changing the password re-checks the confirmation if it was already typed.
  password.addEventListener('input', () => { if (confirm.value) vConfirm(); });
  terms.addEventListener('change', () => { if (F.hasError(terms)) vTerms(); });

  F.setup(form, [vSellerType, vFullName, vEmail, vPhone, vPassword, vConfirm, vTerms]);
});
