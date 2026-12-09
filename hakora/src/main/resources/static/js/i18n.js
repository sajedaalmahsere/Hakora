/* Hakora – simple Arabic / English switcher.
 *
 * Usage in HTML:
 *   data-i18n="key"              -> sets textContent
 *   data-i18n-placeholder="key"  -> sets placeholder
 *   data-i18n-aria="key"         -> sets aria-label
 *   a button with id="langToggle" switches language.
 *
 * Other scripts can call Hakora.t('key') to get a translated string,
 * and listen for the "hakora:langchange" event on document.
 */
(function () {
  const STORAGE_KEY = 'hakora-lang';
  const DEFAULT_LANG = 'ar';

  const dict = {
    ar: {
      'brand.name': 'حاكورة',
      'brand.tagline': 'سوق المنتجات البلدية',
      'lang.switch': 'English',
      'lang.switchAria': 'Switch to English',

      'login.pageTitle': 'تسجيل الدخول | حاكورة',
      'login.title': 'أهلاً بعودتك!',
      'login.subtitle': 'سجّل دخولك لتكتشف المنتجات الفلسطينية المحلية وتدعم من يزرعها ويصنعها.',
      'login.email': 'البريد الإلكتروني',
      'login.password': 'كلمة المرور',
      'login.remember': 'تذكرني',
      'login.forgot': 'نسيت كلمة المرور؟',
      'login.submit': 'تسجيل الدخول',
      'login.loading': 'جارٍ تسجيل الدخول...',
      'login.noAccount': 'ليس لديك حساب؟',
      'login.createOne': 'أنشئ حساباً',
      'login.showPassword': 'إظهار كلمة المرور',
      'login.hidePassword': 'إخفاء كلمة المرور',

      'err.emailRequired': 'الرجاء إدخال البريد الإلكتروني',
      'err.emailInvalid': 'أدخل بريداً إلكترونياً صحيحاً مثل name@example.com',
      'err.passwordRequired': 'الرجاء إدخال كلمة المرور',
      'err.badCredentials': 'البريد الإلكتروني أو كلمة المرور غير صحيحة',

      'promo.title': 'من الحاكورة إلى بيتك',
      'promo.item1': 'منتجات طازجة من مزارعين ومنتجين فلسطينيين',
      'promo.item2': 'تعرّف على البائع ومدينته قبل الشراء',
      'promo.item3': 'توصيل من البائع أو استلام مباشر منه',

      'footer.text': '© 2026 حاكورة · من الحاكورة إلى بيتك',
    },
    en: {
      'brand.name': 'حاكورة',
      'brand.tagline': 'Local Palestinian market',
      'lang.switch': 'العربية',
      'lang.switchAria': 'التبديل إلى العربية',

      'login.pageTitle': 'Log in | Hakoura',
      'login.title': 'Welcome Back!',
      'login.subtitle': 'Sign in to discover and support local Palestinian products.',
      'login.email': 'Email address',
      'login.password': 'Password',
      'login.remember': 'Remember me',
      'login.forgot': 'Forgot password?',
      'login.submit': 'Log in',
      'login.loading': 'Logging in...',
      'login.noAccount': "Don't have an account?",
      'login.createOne': 'Create one.',
      'login.showPassword': 'Show password',
      'login.hidePassword': 'Hide password',

      'err.emailRequired': 'Please enter your email address',
      'err.emailInvalid': 'Enter a valid email, like name@example.com',
      'err.passwordRequired': 'Please enter your password',
      'err.badCredentials': 'Incorrect email or password',

      'promo.title': 'From the garden to your home',
      'promo.item1': 'Fresh products from Palestinian farmers and home producers',
      'promo.item2': 'Know the seller and their city before you buy',
      'promo.item3': 'Delivery by the seller, or pick up in person',

      'footer.text': '© 2026 Hakoura · From the garden to your home',
    },
  };

  let current = localStorage.getItem(STORAGE_KEY) || DEFAULT_LANG;
  if (!dict[current]) current = DEFAULT_LANG;

  function t(key) {
    return (dict[current] && dict[current][key]) || key;
  }

  function apply() {
    const html = document.documentElement;
    html.lang = current;
    html.dir = current === 'ar' ? 'rtl' : 'ltr';

    document.querySelectorAll('[data-i18n]').forEach((el) => {
      el.textContent = t(el.dataset.i18n);
    });
    document.querySelectorAll('[data-i18n-placeholder]').forEach((el) => {
      el.placeholder = t(el.dataset.i18nPlaceholder);
    });
    document.querySelectorAll('[data-i18n-aria]').forEach((el) => {
      el.setAttribute('aria-label', t(el.dataset.i18nAria));
    });

    const titleKey = document.body && document.body.dataset.titleKey;
    if (titleKey) document.title = t(titleKey);

    html.classList.add('i18n-ready');
    document.dispatchEvent(new CustomEvent('hakora:langchange', { detail: { lang: current } }));
  }

  function setLang(lang) {
    if (!dict[lang]) return;
    current = lang;
    localStorage.setItem(STORAGE_KEY, lang);
    apply();
  }

  // Set direction as early as possible to avoid layout jump.
  document.documentElement.lang = current;
  document.documentElement.dir = current === 'ar' ? 'rtl' : 'ltr';

  document.addEventListener('DOMContentLoaded', () => {
    apply();
    const toggle = document.getElementById('langToggle');
    if (toggle) {
      toggle.addEventListener('click', () => setLang(current === 'ar' ? 'en' : 'ar'));
    }
  });

  window.Hakora = { t, setLang, get lang() { return current; } };
})();
