<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Hakora – Login page (frontend only)

  Assets:
    /css/login.css              custom styles (spinner, fonts tweaks)
    /js/tailwind-config.js      shared Tailwind theme (colors, fonts)
    /js/i18n.js                 Arabic / English switcher
    /js/login.js                validation, show/hide password, loading state
    /img/login-illustration.svg side illustration

  Form contract for the backend:
    POST  ${contextPath}/login
    fields: email, password, remember ("on" when checked)

  Optional request attributes the controller can set:
    loginError  – i18n key shown above the form (e.g. "err.badCredentials")
    email       – previously typed email, refilled after a failed login
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>تسجيل الدخول | حاكورة</title>

  <!-- Fonts -->
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans+Arabic:wght@400;500;600;700&family=Inter:wght@400;500;600;700&family=Noto+Serif:wght@700&display=swap" rel="stylesheet">

  <!-- Tailwind (CDN) + shared theme -->
  <script src="https://cdn.tailwindcss.com"></script>
  <script src="${ctx}/js/tailwind-config.js"></script>

  <!-- Page styles & scripts -->
  <link rel="stylesheet" href="${ctx}/css/login.css">
  <script src="${ctx}/js/i18n.js"></script>
  <script src="${ctx}/js/login.js" defer></script>
</head>

<body class="min-h-screen bg-cream-50 font-sans text-brand-900 antialiased" data-title-key="login.pageTitle">
<div class="min-h-screen lg:grid lg:grid-cols-2">

  <!-- ===================== FORM SIDE ===================== -->
  <main class="flex min-h-screen flex-col px-5 py-6 sm:px-10 lg:px-16">

    <!-- Header: logo + language switch -->
    <header class="flex items-center justify-between">
      <a href="${ctx}/" class="flex items-center gap-3">
        <span class="grid h-11 w-11 place-items-center rounded-xl bg-brand-700 text-white shadow-sm">
          <!-- leaf icon -->
          <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/>
            <path d="M5 19 13 11"/>
          </svg>
        </span>
        <span class="leading-tight">
          <span class="block text-xl font-bold text-brand-800" data-i18n="brand.name">حاكورة</span>
          <span class="block text-xs text-brand-500" data-i18n="brand.tagline">سوق المنتجات البلدية</span>
        </span>
      </a>

      <button id="langToggle" type="button"
              class="flex items-center gap-2 rounded-full border border-cream-200 bg-white px-4 py-2 text-sm font-medium text-brand-800 shadow-sm transition hover:bg-cream-100 focus:outline-none focus:ring-2 focus:ring-brand-200"
              data-i18n-aria="lang.switchAria" aria-label="Switch to English">
        <span data-i18n="lang.switch">English</span>
        <!-- globe icon -->
        <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
          <circle cx="12" cy="12" r="9"/>
          <path d="M3 12h18M12 3c2.5 2.7 3.8 5.7 3.8 9s-1.3 6.3-3.8 9c-2.5-2.7-3.8-5.7-3.8-9S9.5 5.7 12 3Z"/>
        </svg>
      </button>
    </header>

    <!-- Centered content -->
    <section class="mx-auto flex w-full max-w-md flex-1 flex-col justify-center py-8">

      <!-- Mobile banner (hidden on large screens) -->
      <div class="relative mb-8 h-36 overflow-hidden rounded-2xl shadow-card lg:hidden">
        <img src="${ctx}/img/login-illustration.svg" alt="" class="h-full w-full object-cover object-bottom">
        <span class="absolute bottom-3 start-3 flex items-center gap-2 rounded-full bg-white/95 px-3 py-1.5 text-sm font-semibold text-brand-800 shadow">
          <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path d="M3 10.5 12 4l9 6.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1v-9.5Z"/>
          </svg>
          <span data-i18n="promo.title">من الحاكورة إلى بيتك</span>
        </span>
      </div>

      <!-- Title -->
      <h1 class="heading text-3xl font-bold text-brand-900 sm:text-4xl" data-i18n="login.title">أهلاً بعودتك!</h1>
      <p class="mt-3 text-base leading-relaxed text-brand-600/80" data-i18n="login.subtitle">
        سجّل دخولك لتكتشف المنتجات الفلسطينية المحلية وتدعم من يزرعها ويصنعها.
      </p>

      <!-- Server-side error (e.g. wrong credentials) -->
      <c:if test="${not empty loginError}">
        <div role="alert" class="mt-6 flex items-start gap-2 rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
          <svg class="mt-0.5 h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/>
          </svg>
          <%-- loginError is an i18n key (e.g. err.badCredentials); plain text also works --%>
          <span data-i18n="<c:out value='${loginError}'/>"><c:out value="${loginError}" /></span>
        </div>
      </c:if>

      <!-- Login form -->
      <form id="loginForm" action="${ctx}/login" method="post" novalidate class="mt-8 space-y-5">

        <!-- Email -->
        <div>
          <label for="email" class="mb-2 block text-sm font-medium text-brand-800" data-i18n="login.email">البريد الإلكتروني</label>
          <div class="relative">
            <span class="pointer-events-none absolute inset-y-0 start-3 flex items-center text-brand-500">
              <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                <rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/>
              </svg>
            </span>
            <input id="email" name="email" type="email" autocomplete="email" dir="ltr"
                   value="<c:out value='${email}'/>"
                   placeholder="name@example.com"
                   aria-describedby="emailError"
                   class="block w-full rounded-xl border border-transparent bg-brand-50 py-3 pe-4 ps-10 text-start text-brand-900 placeholder:text-brand-500/50 transition focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 focus:ring-brand-200">
          </div>
          <p id="emailError" class="mt-2 hidden items-center gap-1.5 text-sm text-red-600" aria-live="polite">
            <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
              <circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/>
            </svg>
            <span data-msg></span>
          </p>
        </div>

        <!-- Password -->
        <div>
          <label for="password" class="mb-2 block text-sm font-medium text-brand-800" data-i18n="login.password">كلمة المرور</label>
          <div class="relative">
            <span class="pointer-events-none absolute inset-y-0 start-3 flex items-center text-brand-500">
              <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                <rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>
              </svg>
            </span>
            <input id="password" name="password" type="password" autocomplete="current-password" dir="ltr"
                  placeholder="••••••••"
                  aria-describedby="passwordError"
                  class="block w-full rounded-xl border border-transparent bg-brand-50 py-3 pe-11 ps-10 text-start text-brand-900 placeholder:text-brand-500/50 transition focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 focus:ring-brand-200">
            <button id="togglePassword" type="button"
                    class="absolute inset-y-0 end-2 my-auto grid h-8 w-8 place-items-center rounded-lg text-brand-500 transition hover:bg-brand-100 focus:outline-none focus:ring-2 focus:ring-brand-200"
                    data-i18n-aria="login.showPassword" aria-label="إظهار كلمة المرور">
              <svg id="eyeOpen" class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                <path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/>
              </svg>
              <svg id="eyeClosed" class="hidden h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                <path d="M3 3l18 18M10.6 5.1A10.5 10.5 0 0 1 12 5c6.5 0 10 7 10 7a17 17 0 0 1-3.2 4.2M6.6 6.6C3.9 8.4 2 12 2 12s3.5 7 10 7c1.8 0 3.4-.5 4.8-1.3M9.9 9.9a3 3 0 0 0 4.2 4.2"/>
              </svg>
            </button>
          </div>
          <p id="passwordError" class="mt-2 hidden items-center gap-1.5 text-sm text-red-600" aria-live="polite">
            <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
              <circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/>
            </svg>
            <span data-msg></span>
          </p>
        </div>

        <!-- Remember me + forgot password -->
        <div class="flex items-center justify-between text-sm">
          <label class="flex cursor-pointer items-center gap-2 text-brand-800">
            <input type="checkbox" name="remember" checked
                  class="h-4 w-4 rounded border-brand-200 accent-brand-700">
            <span data-i18n="login.remember">تذكرني</span>
          </label>
          <a href="${ctx}/forgot-password" class="font-medium text-brand-700 underline underline-offset-4 hover:text-brand-900" data-i18n="login.forgot">نسيت كلمة المرور؟</a>
        </div>

        <!-- Submit -->
        <button id="submitBtn" type="submit"
                class="flex w-full items-center justify-center gap-2 rounded-xl bg-brand-700 py-3.5 text-base font-semibold text-white shadow-sm transition hover:bg-brand-800 focus:outline-none focus:ring-4 focus:ring-brand-200 disabled:cursor-not-allowed disabled:bg-brand-200 disabled:text-brand-700">
          <span id="submitSpinner" class="spinner hidden" aria-hidden="true"></span>
          <span id="submitText" data-i18n="login.submit">تسجيل الدخول</span>
        </button>
      </form>

      <!-- Register link -->
      <p class="mt-8 text-center text-sm text-brand-600/80">
        <span data-i18n="login.noAccount">ليس لديك حساب؟</span>
        <a href="${ctx}/register" class="font-semibold text-brand-800 underline underline-offset-4 hover:text-brand-900" data-i18n="login.createOne">أنشئ حساباً</a>
      </p>
    </section>

    <!-- Footer -->
    <footer class="text-center text-xs text-brand-500/80">
      <span data-i18n="footer.text">© 2026 حاكورة · من الحاكورة إلى بيتك</span>
    </footer>
  </main>

  <!-- ===================== ILLUSTRATION SIDE (desktop only) ===================== -->
  <aside class="relative hidden overflow-hidden lg:block">
    <img src="${ctx}/img/login-illustration.svg" alt="" class="absolute inset-0 h-full w-full object-cover object-bottom">

    <!-- Promo card -->
    <div class="absolute start-10 top-10 max-w-sm rounded-2xl bg-white/95 p-6 shadow-card backdrop-blur">
      <h2 class="heading text-xl font-bold text-brand-800" data-i18n="promo.title">من الحاكورة إلى بيتك</h2>
      <ul class="mt-4 space-y-3 text-sm text-brand-700">
        <li class="flex items-start gap-3">
          <span class="mt-0.5 grid h-5 w-5 shrink-0 place-items-center rounded-full bg-brand-100 text-brand-700">
            <svg class="h-3 w-3" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><path d="m5 12 5 5 9-10"/></svg>
          </span>
          <span data-i18n="promo.item1">منتجات طازجة من مزارعين ومنتجين فلسطينيين</span>
        </li>
        <li class="flex items-start gap-3">
          <span class="mt-0.5 grid h-5 w-5 shrink-0 place-items-center rounded-full bg-brand-100 text-brand-700">
            <svg class="h-3 w-3" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><path d="m5 12 5 5 9-10"/></svg>
          </span>
          <span data-i18n="promo.item2">تعرّف على البائع ومدينته قبل الشراء</span>
        </li>
        <li class="flex items-start gap-3">
          <span class="mt-0.5 grid h-5 w-5 shrink-0 place-items-center rounded-full bg-brand-100 text-brand-700">
            <svg class="h-3 w-3" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><path d="m5 12 5 5 9-10"/></svg>
          </span>
          <span data-i18n="promo.item3">توصيل من البائع أو استلام مباشر منه</span>
        </li>
      </ul>
    </div>
  </aside>

</div>
</body>
</html>
