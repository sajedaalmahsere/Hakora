/* Hakora – simple Arabic / English switcher.
 *
 * Usage in HTML:
 *   data-i18n="key"              -> sets textContent
 *   data-i18n-placeholder="key"  -> sets placeholder
 *   data-i18n-aria="key"         -> sets aria-label
 *   data-i18n-alt="key"          -> sets alt (image description)
 *   a button with id="langToggle" or data-lang-toggle switches language.
 *
 * Other scripts can call Hakora.t('key') to get a translated string,
 * and listen for the "hakora:langchange" event on document.
 *
 * Page-specific text: a page script can register its own keys with
 *   Hakora.add({ ar: {...}, en: {...} });
 * (call it at the top level of a deferred script, so it runs before the page is translated).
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

      /* ---- shared form labels ---- */
      'form.fullName': 'الاسم الكامل',
      'form.fullNamePh': 'مثال: ليلى أحمد',
      'form.email': 'البريد الإلكتروني',
      'form.phone': 'رقم الهاتف',
      'form.password': 'كلمة المرور',
      'form.confirmPassword': 'تأكيد كلمة المرور',
      'form.passwordHelp': '8 أحرف على الأقل.',
      'form.showPassword': 'إظهار كلمة المرور',
      'form.hidePassword': 'إخفاء كلمة المرور',

      /* ---- login ---- */
      'login.pageTitle': 'تسجيل الدخول | حاكورة',
      'login.title': 'أهلاً بعودتك!',
      'login.subtitle': 'سجّل دخولك لتكتشف المنتجات الفلسطينية المحلية وتدعم من يزرعها ويصنعها.',
      'login.remember': 'تذكرني',
      'login.forgot': 'نسيت كلمة المرور؟',
      'login.submit': 'تسجيل الدخول',
      'login.loading': 'جارٍ تسجيل الدخول...',
      'login.noAccount': 'ليس لديك حساب؟',
      'login.createOne': 'أنشئ حساباً',
      'login.loggedOut': 'تم تسجيل خروجك.',
      'login.registered': 'تم إنشاء حسابك. سجّل دخولك الآن.',

      /* ---- register ---- */
      'register.pageTitle': 'إنشاء حساب | حاكورة',
      'register.title': 'إنشاء حساب',
      'register.subtitle': 'انضم إلى حاكورة مجاناً، واختر كيف تريد استخدامها.',
      'register.typeQ': 'كيف ستستخدم حاكورة؟',
      'register.buyer': 'مشترٍ',
      'register.buyerDesc': 'اكتشف المنتجات المحلية الطازجة واشترِها.',
      'register.seller': 'بائع',
      'register.sellerDesc': 'بِع منتجاتك الزراعية أو أكلك البيتي.',
      'register.sellerQ': 'ما نوع البائع؟',
      'register.farmer': 'مزارع',
      'register.farmerDesc': 'تبيع منتجات زراعية طازجة: خضار، فواكه، زيت، منتجات موسمية.',
      'register.home': 'منتج منزلي',
      'register.homeDesc': 'تبيع منتجات بيتية مثل المخللات والمربى والأكلات التقليدية.',
      'register.terms1': 'أوافق على',
      'register.terms2': 'الشروط والأحكام',
      'register.terms3': 'و',
      'register.terms4': 'سياسة الخصوصية',
      'register.submit': 'إنشاء حساب',
      'register.loading': 'جارٍ إنشاء الحساب…',
      'register.haveAccount': 'لديك حساب؟',
      'register.signIn': 'سجّل الدخول',

      /* ---- errors ---- */
      'err.emailRequired': 'الرجاء إدخال البريد الإلكتروني',
      'err.emailInvalid': 'أدخل بريداً إلكترونياً صحيحاً مثل name@example.com',
      'err.emailTaken': 'هذا البريد الإلكتروني مسجّل مسبقاً',
      'err.passwordRequired': 'الرجاء إدخال كلمة المرور',
      'err.passwordShort': 'كلمة المرور يجب أن تكون 8 أحرف على الأقل.',
      'err.confirmRequired': 'الرجاء تأكيد كلمة المرور',
      'err.passwordMismatch': 'كلمتا المرور غير متطابقتين.',
      'err.nameRequired': 'اكتب اسمك الكامل.',
      'err.phoneRequired': 'الرجاء إدخال رقم الهاتف',
      'err.phoneInvalid': 'أدخل رقم هاتف صحيح، مثل 0599123456.',
      'err.termsRequired': 'يجب الموافقة على الشروط للمتابعة.',
      'err.sellerTypeRequired': 'اختر نوع البائع.',
      'err.badCredentials': 'البريد الإلكتروني أو كلمة المرور غير صحيحة',
      'err.passwordLong': 'كلمة المرور طويلة جداً (72 حرفاً كحد أقصى).',
      'err.roleRequired': 'اختر نوع الحساب: مشترٍ أو بائع.',
      'err.loginRequired': 'سجّل دخولك أولاً للمتابعة.',
      'err.server': 'حدث خطأ غير متوقع. حاول مرة أخرى بعد قليل.',

      /* ---- illustration cards ---- */
      'promo.title': 'من الحاكورة إلى بيتك',
      'promo.item1': 'منتجات طازجة من مزارعين ومنتجين فلسطينيين',
      'promo.item2': 'تعرّف على البائع ومدينته قبل الشراء',
      'promo.item3': 'توصيل من البائع أو استلام مباشر منه',
      'promoReg.title': 'انضم إلى مجتمع حاكورة',
      'promoReg.item1': 'المشترون يصلون مباشرة إلى المنتج المحلي',
      'promoReg.item2': 'البائعون يعرضون منتجاتهم ويديرون طلباتهم بسهولة',
      'promoReg.item3': 'توصيل من البائع أو استلام مباشر منه',


      /* ---- site navbar & footer (shared by all store pages) ---- */
      'nav.mainMenu': 'القائمة الرئيسية',
      'nav.home': 'الرئيسية',
      'nav.products': 'المنتجات',
      'nav.categories': 'الفئات',
      'nav.about': 'من نحن',
      'nav.vision': 'رؤيتنا',
      'nav.login': 'تسجيل الدخول',
      'nav.register': 'إنشاء حساب',
      'nav.menu': 'القائمة',
      'nav.currency': 'العملة',
      'nav.search': 'بحث',
      'nav.searchPh': 'ابحث…',
      /* ---- stock badge in words (product card, product page) ---- */
      'stock.ok': 'متوفر',
      'stock.out': 'نفد',
      'stock.leftPre': 'باقي',
      'stock.leftPost': 'فقط',
      'ptr.done': 'تم تحديث المنتجات',
      'order.track': 'تتبع الطلب',
      'order.summary': 'ملخص الطلب',
      'order.seller': 'البائع',
      'order.buyer': 'المشتري',
      'product.form.back': 'منتجاتي',
      'product.form.group.info': 'معلومات المنتج',
      'product.form.group.price': 'السعر والكمية',
      'product.form.group.image': 'الصورة',
      'product.form.group.publish': 'النشر',
      'product.form.lifeNote': 'بعد النشر يُعرض المنتج 24 ساعة، ثم يُحذف تلقائياً، أو يُؤرشف إذا كان في طلب.',
      /* ---- store profile: health certificate (home producers only) ---- */
      'seller.cert.title': 'الشهادة الصحية',
      'seller.cert.required': '(إجبارية)',
      'seller.cert.productNote': 'منتجاتك منزلية، لذلك تحتاج شهادة صحية سارية (من وزارة الصحة أو البلدية) لنشر المنتجات أو تعديلها. تظهر للمدير فقط ولا تظهر للمشترين.',
      'seller.cert.note': 'ارفع شهادة صحية سارية (من وزارة الصحة أو البلدية). تظهر للمدير فقط ولا تظهر للمشترين.',
      'seller.cert.file': 'ملف الشهادة',
      'seller.cert.type.PDF': 'ملف PDF',
      'seller.cert.type.JPG': 'صورة JPG',
      'seller.cert.type.PNG': 'صورة PNG',
      'seller.cert.type.WEBP': 'صورة WEBP',
      'seller.cert.uploadedAt': 'تاريخ الرفع',
      'seller.cert.expiresOn': 'تاريخ الانتهاء',
      'seller.cert.noDate': 'غير محدد',
      'seller.cert.status.valid': 'سارية',
      'seller.cert.status.soon': 'تنتهي قريباً',
      'seller.cert.status.expired': 'منتهية',
      'seller.cert.expiredNote': 'يرجى رفع شهادة جديدة.',
      'seller.cert.view': 'عرض الشهادة',
      'seller.cert.change': 'تغيير الملف',
      'seller.cert.remove': 'إزالة الملف',
      'seller.cert.replaceNote': 'سيحل محل الشهادة الحالية عند الحفظ.',
      'seller.cert.choose': 'اختر ملف الشهادة',
      'seller.cert.help': 'PDF أو JPG أو PNG أو WEBP · حتى 5 ميغابايت',
      'seller.cert.errType': 'نوع الملف غير مدعوم. اختر ملف PDF أو صورة JPG أو PNG أو WEBP.',
      'seller.cert.errSize': 'حجم الملف كبير جداً. الحد الأقصى 5 ميغابايت.',
      'seller.cert.chooseAgain': 'لم يُحفظ الملف بسبب الأخطاء أعلاه، لذلك يرجى اختيار الملف مرة أخرى.',
      'seller.cert.expiry': 'تاريخ انتهاء الشهادة',
      'currency.ILS': 'شيكل (₪)',
      'currency.JOD': 'دينار أردني (JOD)',
      'currency.USD': 'دولار أمريكي ($)',
      'currency.EUR': 'يورو (€)',
      'nav.myAccount': 'حسابي',
      'nav.myProfile': 'ملفي الشخصي',
      /* ---- admin (header + product pages; the admin pages' own text is in admin-i18n.js) ---- */
      'admin.badge': 'المدير',
      'admin.menu.name': 'مدير الموقع',
      'admin.nav.overview': 'نظرة عامة',
      'admin.nav.users': 'المستخدمين',
      'admin.nav.sellers': 'البائعين',
      'admin.nav.products': 'المنتجات',
      'admin.nav.orders': 'الطلبات',
      'admin.noBuy': 'حساب المدير لا يمكنه الشراء',
      /* ---- 404 page ---- */
      'notFound.title': 'الصفحة غير موجودة',
      'notFound.text': 'لم نجد ما تبحث عنه. ربما الرابط قديم أو غير صحيح.',
      'notFound.dashboard': 'لوحة التحكم',
      'notFound.home': 'الصفحة الرئيسية',
      'nav.sellerOverview': 'نظرة عامة',
      'nav.myProducts': 'منتجاتي',
      'nav.sellerOrders': 'الطلبات',
      'nav.store': 'ملف المتجر',
      'nav.myPurchases': 'مشترياتي',
      'nav.market': 'السوق',
      'nav.logout': 'تسجيل الخروج',
      'nav.cart': 'السلة',
      'site.footer.desc': 'سوق إلكتروني يربط المزارعين والمنتجين المنزليين الفلسطينيين بالزبائن مباشرة.',
      'site.footer.quick': 'روابط سريعة',
      'site.footer.contact': 'تواصل معنا',
      'site.footer.email': 'البريد',
      'site.footer.phone': 'الهاتف',
      'site.footer.location': 'فلسطين',
      'site.footer.copy': '© 2026 حاكورة. جميع الحقوق محفوظة.',
    },
    en: {
      'brand.name': 'حاكورة',
      'brand.tagline': 'Local Palestinian market',
      'lang.switch': 'العربية',
      'lang.switchAria': 'التبديل إلى العربية',

      /* ---- shared form labels ---- */
      'form.fullName': 'Full name',
      'form.fullNamePh': 'e.g. Layla Ahmad',
      'form.email': 'Email address',
      'form.phone': 'Phone number',
      'form.password': 'Password',
      'form.confirmPassword': 'Confirm password',
      'form.passwordHelp': 'At least 8 characters.',
      'form.showPassword': 'Show password',
      'form.hidePassword': 'Hide password',

      /* ---- login ---- */
      'login.pageTitle': 'Log in | Hakoura',
      'login.title': 'Welcome Back!',
      'login.subtitle': 'Sign in to discover and support local Palestinian products.',
      'login.remember': 'Remember me',
      'login.forgot': 'Forgot password?',
      'login.submit': 'Log in',
      'login.loading': 'Logging in...',
      'login.noAccount': "Don't have an account?",
      'login.createOne': 'Create one.',
      'login.loggedOut': 'You have been logged out.',
      'login.registered': 'Your account was created. Please log in.',

      /* ---- register ---- */
      'register.pageTitle': 'Create account | Hakoura',
      'register.title': 'Create your account',
      'register.subtitle': 'Join Hakoura for free and choose how you want to use it.',
      'register.typeQ': 'How will you use Hakoura?',
      'register.buyer': 'Buyer',
      'register.buyerDesc': 'Discover and buy fresh local products.',
      'register.seller': 'Seller',
      'register.sellerDesc': 'Sell your agricultural products or homemade food.',
      'register.sellerQ': 'What kind of seller are you?',
      'register.farmer': 'Farmer',
      'register.farmerDesc': 'You sell fresh agricultural products: vegetables, fruits, oil, seasonal produce.',
      'register.home': 'Home Producer',
      'register.homeDesc': 'You sell homemade products such as pickles, jams and traditional food.',
      'register.terms1': 'I agree to the',
      'register.terms2': 'Terms and Conditions',
      'register.terms3': 'and',
      'register.terms4': 'Privacy Policy',
      'register.submit': 'Create account',
      'register.loading': 'Creating account…',
      'register.haveAccount': 'Already have an account?',
      'register.signIn': 'Sign in.',

      /* ---- errors ---- */
      'err.emailRequired': 'Please enter your email address',
      'err.emailInvalid': 'Enter a valid email, like name@example.com',
      'err.emailTaken': 'This email is already registered',
      'err.passwordRequired': 'Please enter your password',
      'err.passwordShort': 'Password must be at least 8 characters.',
      'err.confirmRequired': 'Please confirm your password',
      'err.passwordMismatch': 'Passwords do not match.',
      'err.nameRequired': 'Enter your full name.',
      'err.phoneRequired': 'Please enter your phone number',
      'err.phoneInvalid': 'Enter a valid phone number, like 0599123456.',
      'err.termsRequired': 'Please accept the terms to continue.',
      'err.sellerTypeRequired': 'Choose a seller type.',
      'err.badCredentials': 'Incorrect email or password',
      'err.passwordLong': 'Password is too long (72 characters max).',
      'err.roleRequired': 'Choose an account type: buyer or seller.',
      'err.loginRequired': 'Please log in first to continue.',
      'err.server': 'Something went wrong. Please try again in a moment.',

      /* ---- illustration cards ---- */
      'promo.title': 'From the garden to your home',
      'promo.item1': 'Fresh products from Palestinian farmers and home producers',
      'promo.item2': 'Know the seller and their city before you buy',
      'promo.item3': 'Delivery by the seller, or pick up in person',
      'promoReg.title': 'Join the Hakoura community',
      'promoReg.item1': 'Buyers reach local products directly',
      'promoReg.item2': 'Sellers list products and manage orders easily',
      'promoReg.item3': 'Delivery by the seller, or pick up in person',


      /* ---- site navbar & footer (shared by all store pages) ---- */
      'nav.mainMenu': 'Main menu',
      'nav.home': 'Home',
      'nav.products': 'Products',
      'nav.categories': 'Categories',
      'nav.about': 'About Us',
      'nav.vision': 'Our Vision',
      'nav.login': 'Login',
      'nav.register': 'Register',
      'nav.menu': 'Menu',
      'nav.currency': 'Currency',
      'nav.search': 'Search',
      'nav.searchPh': 'Search…',
      /* ---- stock badge in words ---- */
      'stock.ok': 'In stock',
      'stock.out': 'Sold out',
      'stock.leftPre': 'Only',
      'stock.leftPost': 'left',
      'ptr.done': 'Products updated',
      'order.track': 'Track order',
      'order.summary': 'Order summary',
      'order.seller': 'Seller',
      'order.buyer': 'Buyer',
      'product.form.back': 'My products',
      'product.form.group.info': 'Product details',
      'product.form.group.price': 'Price and quantity',
      'product.form.group.image': 'Photo',
      'product.form.group.publish': 'Publishing',
      'product.form.lifeNote': 'After publishing, the product is shown for 24 hours, then deleted automatically, or archived if it is part of an order.',
      /* ---- store profile: health certificate (home producers only) ---- */
      'seller.cert.title': 'Health certificate',
      'seller.cert.required': '(required)',
      'seller.cert.productNote': 'Your products are home-made, so you need a valid health certificate (from the Ministry of Health or the municipality) to publish or edit products. Only the admin sees it; buyers never do.',
      'seller.cert.note': 'Upload a valid health certificate (from the Ministry of Health or the municipality). Only the admin sees it; buyers never do.',
      'seller.cert.file': 'Certificate file',
      'seller.cert.type.PDF': 'PDF file',
      'seller.cert.type.JPG': 'JPG image',
      'seller.cert.type.PNG': 'PNG image',
      'seller.cert.type.WEBP': 'WEBP image',
      'seller.cert.uploadedAt': 'Uploaded on',
      'seller.cert.expiresOn': 'Expires on',
      'seller.cert.noDate': 'Not given',
      'seller.cert.status.valid': 'Valid',
      'seller.cert.status.soon': 'Expires soon',
      'seller.cert.status.expired': 'Expired',
      'seller.cert.expiredNote': 'Please upload a new certificate.',
      'seller.cert.view': 'View certificate',
      'seller.cert.change': 'Change file',
      'seller.cert.remove': 'Remove file',
      'seller.cert.replaceNote': 'It will replace the current certificate when you save.',
      'seller.cert.choose': 'Choose the certificate file',
      'seller.cert.help': 'PDF, JPG, PNG or WEBP · up to 5 MB',
      'seller.cert.errType': 'This file type is not supported. Choose a PDF file or a JPG, PNG or WEBP image.',
      'seller.cert.errSize': 'The file is too large. The maximum is 5 MB.',
      'seller.cert.chooseAgain': 'The file was not saved because of the errors above, so please choose it again.',
      'seller.cert.expiry': 'Certificate expiry date',
      'currency.ILS': 'Shekel (₪)',
      'currency.JOD': 'Jordanian dinar (JOD)',
      'currency.USD': 'US dollar ($)',
      'currency.EUR': 'Euro (€)',
      'nav.myAccount': 'My account',
      'nav.myProfile': 'My profile',
      /* ---- admin (header + product pages; the admin pages' own text is in admin-i18n.js) ---- */
      'admin.badge': 'Admin',
      'admin.menu.name': 'Site admin',
      'admin.nav.overview': 'Overview',
      'admin.nav.users': 'Users',
      'admin.nav.sellers': 'Sellers',
      'admin.nav.products': 'Products',
      'admin.nav.orders': 'Orders',
      'admin.noBuy': 'The admin account can’t buy',
      /* ---- 404 page ---- */
      'notFound.title': 'Page not found',
      'notFound.text': 'We couldn’t find what you are looking for. The link may be old or wrong.',
      'notFound.dashboard': 'Dashboard',
      'notFound.home': 'Home page',
      'nav.sellerOverview': 'Overview',
      'nav.myProducts': 'My products',
      'nav.sellerOrders': 'Orders',
      'nav.store': 'Store profile',
      'nav.myPurchases': 'My purchases',
      'nav.market': 'Market',
      'nav.logout': 'Logout',
      'nav.cart': 'Cart',
      'site.footer.desc': 'An online marketplace connecting Palestinian farmers and home producers directly with customers.',
      'site.footer.quick': 'Quick Links',
      'site.footer.contact': 'Contact',
      'site.footer.email': 'Email',
      'site.footer.phone': 'Phone',
      'site.footer.location': 'Palestine',
      'site.footer.copy': '© 2026 Hakoura. All rights reserved.',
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
    document.querySelectorAll('[data-i18n-alt]').forEach((el) => {
      el.alt = t(el.dataset.i18nAlt);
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
    document.querySelectorAll('#langToggle, [data-lang-toggle]').forEach((btn) => {
      btn.addEventListener('click', () => setLang(current === 'ar' ? 'en' : 'ar'));
    });
  });

  /** Merge extra translations: add({ ar: {...}, en: {...} }) */
  function add(extra) {
    Object.keys(extra).forEach((lang) => {
      dict[lang] = Object.assign(dict[lang] || {}, extra[lang]);
    });
  }

  window.Hakora = { t, add, setLang, get lang() { return current; } };
})();
