<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Hakora – Login page (frontend only)

  Shared pieces:  WEB-INF/partials/auth-*.jsp   (head, header, banner, aside, footer)
                  WEB-INF/tags/*.tag            (<hk:field>, <hk:submit>, <hk:alert>)
  Page script:    /js/login.js

  Form contract (checked by Spring Security, see config/SecurityConfig):
    POST  ${contextPath}/login
    fields: email, password, _csrf, remember ("on" when checked; not used yet)

  Messages come from the URL: ?error (wrong email or password), ?logout, ?registered.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="تسجيل الدخول | حاكورة" />
<c:set var="promoKey" value="promo" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/auth-head.jsp" %>
  <script src="${ctx}/js/login.js" defer></script>
</head>

<body class="min-h-screen bg-cream-50 font-sans text-brand-900 antialiased" data-title-key="login.pageTitle">
<div class="min-h-screen lg:grid lg:grid-cols-2">

  <!-- ===================== FORM SIDE ===================== -->
  <main class="flex min-h-screen flex-col px-5 py-6 sm:px-10 lg:px-16">
<%@ include file="/WEB-INF/partials/auth-header.jsp" %>

    <section class="mx-auto flex w-full max-w-md flex-1 flex-col justify-center py-8">
<%@ include file="/WEB-INF/partials/auth-banner.jsp" %>

      <h1 class="heading text-3xl font-bold text-brand-900 sm:text-4xl" data-i18n="login.title"></h1>
      <p class="mt-3 text-base leading-relaxed text-brand-600/80" data-i18n="login.subtitle"></p>

      <%-- Spring Security sends the user back here with ?error, ?logout; registration with ?registered --%>
      <c:if test="${param.error != null}"><hk:alert key="err.badCredentials" /></c:if>
      <c:if test="${param.logout != null}"><hk:alert key="login.loggedOut" type="success" /></c:if>
      <c:if test="${param.registered != null}"><hk:alert key="login.registered" type="success" /></c:if>

      <form id="loginForm" action="${ctx}/login" method="post" novalidate class="mt-8 space-y-5">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

        <hk:field id="email" type="email" labelKey="form.email" icon="mail"
                  autocomplete="email" placeholder="name@example.com" value="${email}" />

        <hk:field id="password" type="password" labelKey="form.password" icon="lock"
                  autocomplete="current-password" placeholder="••••••••" passwordToggle="true" />

        <!-- Remember me + forgot password -->
        <div class="flex items-center justify-between text-sm">
          <label class="flex cursor-pointer items-center gap-2 text-brand-800">
            <input type="checkbox" name="remember" checked class="h-4 w-4 rounded border-brand-200 accent-brand-700">
            <span data-i18n="login.remember"></span>
          </label>
          <a href="${ctx}/forgot-password" class="font-medium text-brand-700 underline underline-offset-4 hover:text-brand-900" data-i18n="login.forgot"></a>
        </div>

        <hk:submit idleKey="login.submit" loadingKey="login.loading" />
      </form>

      <p class="mt-8 text-center text-sm text-brand-600/80">
        <span data-i18n="login.noAccount"></span>
        <a href="${ctx}/register" class="font-semibold text-brand-800 underline underline-offset-4 hover:text-brand-900" data-i18n="login.createOne"></a>
      </p>
    </section>

<%@ include file="/WEB-INF/partials/auth-footer.jsp" %>
  </main>

  <!-- ===================== ILLUSTRATION SIDE (desktop only) ===================== -->
<%@ include file="/WEB-INF/partials/auth-aside.jsp" %>

</div>
</body>
</html>
