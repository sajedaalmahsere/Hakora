<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Hakora – Register page (frontend only)

  Shared pieces:  WEB-INF/partials/auth-*.jsp   (head, header, banner, aside, footer)
                  WEB-INF/tags/*.tag            (<hk:field>, <hk:submit>, <hk:alert>)
  Page script:    /js/register.js

  Form contract for the backend:
    POST  ${contextPath}/register
    fields: role             BUYER | SELLER
            sellerType       FARMER | HOME_PRODUCER   (only sent when role = SELLER)
            fullName, email, phone, password, confirmPassword
            terms            "on" when checked

  Optional request attributes the controller can set (after a failed submit):
    registerError   – i18n key shown above the form
    fieldErrors     – Map<String,String>: field name -> i18n key (e.g. email -> "err.emailTaken")
    fullName, email, phone, role, sellerType – values to refill (never refill passwords)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="إنشاء حساب | حاكورة" />
<c:set var="promoKey" value="promoReg" />
<c:set var="isSeller" value="${role == 'SELLER'}" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/auth-head.jsp" %>
  <script src="${ctx}/js/register.js" defer></script>
</head>

<body class="min-h-screen bg-cream-50 font-sans text-brand-900 antialiased" data-title-key="register.pageTitle">
<div class="min-h-screen lg:grid lg:grid-cols-2">

  <!-- ===================== FORM SIDE ===================== -->
  <main class="flex min-h-screen flex-col px-5 py-6 sm:px-10 lg:px-16">
<%@ include file="/WEB-INF/partials/auth-header.jsp" %>

    <section class="mx-auto flex w-full max-w-md flex-1 flex-col justify-center py-8">
<%@ include file="/WEB-INF/partials/auth-banner.jsp" %>

      <h1 class="heading text-3xl font-bold text-brand-900 sm:text-4xl" data-i18n="register.title"></h1>
      <p class="mt-3 text-base leading-relaxed text-brand-600/80" data-i18n="register.subtitle"></p>

      <hk:alert key="${registerError}" />

      <form id="registerForm" action="${ctx}/register" method="post" novalidate class="mt-8 space-y-5">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

        <!-- ========== Account type: Buyer / Seller ========== -->
        <fieldset>
          <legend class="mb-3 text-sm font-semibold text-brand-800" data-i18n="register.typeQ"></legend>
          <div class="grid grid-cols-2 gap-3">

            <label class="cursor-pointer">
              <input type="radio" name="role" value="BUYER" class="peer sr-only" ${isSeller ? '' : 'checked'}>
              <span class="relative flex h-full flex-col items-start gap-2 rounded-2xl border-2 border-cream-200 bg-white p-4 text-start transition hover:border-brand-500/60 hover:shadow-card peer-checked:border-brand-700 peer-checked:bg-brand-50 peer-focus-visible:ring-4 peer-focus-visible:ring-brand-200 peer-checked:[&_.icon-box]:bg-brand-700 peer-checked:[&_.icon-box]:text-white peer-checked:[&_.check]:grid">
                <span class="icon-box grid h-11 w-11 place-items-center rounded-xl bg-brand-100 text-brand-700 transition">
                  <!-- basket icon -->
                  <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M3 10h18l-2 10H5z"/><path d="m8 10 4-6 4 6"/><path d="M9 14v3M12 14v3M15 14v3"/>
                  </svg>
                </span>
                <span class="font-bold" data-i18n="register.buyer"></span>
                <span class="text-sm leading-relaxed text-brand-600/80" data-i18n="register.buyerDesc"></span>
                <span class="check absolute end-3 top-3 hidden h-6 w-6 place-items-center rounded-full bg-brand-700 text-white">
                  <svg class="h-3.5 w-3.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg>
                </span>
              </span>
            </label>

            <label class="cursor-pointer">
              <input type="radio" name="role" value="SELLER" class="peer sr-only" ${isSeller ? 'checked' : ''}>
              <span class="relative flex h-full flex-col items-start gap-2 rounded-2xl border-2 border-cream-200 bg-white p-4 text-start transition hover:border-brand-500/60 hover:shadow-card peer-checked:border-brand-700 peer-checked:bg-brand-50 peer-focus-visible:ring-4 peer-focus-visible:ring-brand-200 peer-checked:[&_.icon-box]:bg-brand-700 peer-checked:[&_.icon-box]:text-white peer-checked:[&_.check]:grid">
                <span class="icon-box grid h-11 w-11 place-items-center rounded-xl bg-brand-100 text-brand-700 transition">
                  <!-- shop icon -->
                  <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M4 9 5.5 4h13L20 9"/><path d="M4 9h16v2a2.7 2.7 0 0 1-5.3 0 2.7 2.7 0 0 1-5.4 0A2.7 2.7 0 0 1 4 11z"/><path d="M5 13v7h14v-7M10 20v-4h4v4"/>
                  </svg>
                </span>
                <span class="font-bold" data-i18n="register.seller"></span>
                <span class="text-sm leading-relaxed text-brand-600/80" data-i18n="register.sellerDesc"></span>
                <span class="check absolute end-3 top-3 hidden h-6 w-6 place-items-center rounded-full bg-brand-700 text-white">
                  <svg class="h-3.5 w-3.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg>
                </span>
              </span>
            </label>
          </div>
        </fieldset>

        <!-- ========== Seller type (only for sellers; register.js shows/hides it) ========== -->
        <fieldset id="sellerType" class="${isSeller ? '' : 'hidden'} space-y-2.5 rounded-2xl border border-brand-200 bg-brand-50 p-4"
                  aria-describedby="sellerTypeError">
          <legend class="px-1.5 text-sm font-semibold text-brand-800" data-i18n="register.sellerQ"></legend>

          <c:forEach var="opt" items="FARMER:farmer,HOME_PRODUCER:home">
            <c:set var="optValue" value="${opt.split(':')[0]}" />
            <c:set var="optKey" value="${opt.split(':')[1]}" />
            <label class="block cursor-pointer">
              <input type="radio" name="sellerType" value="${optValue}" class="peer sr-only"
                    ${sellerType == optValue or (empty sellerType and optValue == 'FARMER') ? 'checked' : ''}>
              <span class="flex min-h-16 items-center gap-3 rounded-xl border-2 border-transparent bg-white px-4 py-2.5 text-start transition hover:border-brand-500/60 peer-checked:border-brand-700 peer-focus-visible:ring-4 peer-focus-visible:ring-brand-200 peer-checked:[&_.ring-dot]:border-brand-700 peer-checked:[&_.dot]:block">
                <span class="ring-dot grid h-5 w-5 shrink-0 place-items-center rounded-full border-2 border-brand-500">
                  <span class="dot hidden h-2.5 w-2.5 rounded-full bg-brand-700"></span>
                </span>
                <span class="flex flex-col gap-0.5">
                  <span class="font-semibold" data-i18n="register.${optKey}"></span>
                  <span class="text-[13px] leading-normal text-brand-600/80" data-i18n="register.${optKey}Desc"></span>
                </span>
              </span>
            </label>
          </c:forEach>

          <p id="sellerTypeError" class="hidden items-center gap-1.5 text-sm text-red-600" aria-live="polite">
            <span data-msg></span>
          </p>
        </fieldset>

        <!-- ========== Personal details ========== -->
        <hk:field id="fullName" labelKey="form.fullName" icon="user" dir="auto"
                  autocomplete="name" placeholderKey="form.fullNamePh"
                  value="${fullName}" errorKey="${fieldErrors.fullName}" />

        <hk:field id="email" type="email" labelKey="form.email" icon="mail"
                  autocomplete="email" placeholder="name@example.com"
                  value="${email}" errorKey="${fieldErrors.email}" />

        <hk:field id="phone" type="tel" labelKey="form.phone" icon="phone"
                  autocomplete="tel" placeholder="0599 123 456"
                  value="${phone}" errorKey="${fieldErrors.phone}" />

        <hk:field id="password" type="password" labelKey="form.password" icon="lock"
                  autocomplete="new-password" placeholder="••••••••" passwordToggle="true"
                  helpKey="form.passwordHelp" errorKey="${fieldErrors.password}" />

        <hk:field id="confirmPassword" type="password" labelKey="form.confirmPassword" icon="lock"
                  autocomplete="new-password" placeholder="••••••••" passwordToggle="true"
                  errorKey="${fieldErrors.confirmPassword}" />

        <!-- ========== Terms ========== -->
        <div>
          <label class="flex min-h-11 cursor-pointer items-start gap-2.5 text-sm leading-relaxed text-brand-800">
            <input id="terms" type="checkbox" name="terms" aria-describedby="termsError"
                   class="mt-1 h-4 w-4 shrink-0 accent-brand-700">
            <span>
              <span data-i18n="register.terms1"></span>
              <a href="${ctx}/terms" target="_blank" class="font-semibold text-brand-700 underline underline-offset-4 hover:text-brand-900" data-i18n="register.terms2"></a>
              <span data-i18n="register.terms3"></span>
              <a href="${ctx}/privacy" target="_blank" class="font-semibold text-brand-700 underline underline-offset-4 hover:text-brand-900" data-i18n="register.terms4"></a>
            </span>
          </label>
          <p id="termsError" class="mt-1 hidden items-center gap-1.5 text-sm text-red-600" aria-live="polite">
            <span data-msg></span>
          </p>
        </div>

        <hk:submit idleKey="register.submit" loadingKey="register.loading" />
      </form>

      <p class="mt-8 text-center text-sm text-brand-600/80">
        <span data-i18n="register.haveAccount"></span>
        <a href="${ctx}/login" class="font-semibold text-brand-800 underline underline-offset-4 hover:text-brand-900" data-i18n="register.signIn"></a>
      </p>
    </section>

<%@ include file="/WEB-INF/partials/auth-footer.jsp" %>
  </main>

  <!-- ===================== ILLUSTRATION SIDE (desktop only) ===================== -->
<%@ include file="/WEB-INF/partials/auth-aside.jsp" %>

</div>
</body>
</html>
