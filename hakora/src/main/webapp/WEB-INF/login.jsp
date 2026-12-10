<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Hakora – Login page (frontend only)

  Shared pieces:  WEB-INF/partials/auth-*.jsp   (head, header, banner, green aside, footer)
                  css/hakoura.css (hk-* classes)
                  WEB-INF/tags/*.tag            (<hk:field>, <hk:submit>, <hk:alert>)
  Page script:    /js/login.js

  Form contract for the backend:
    POST  ${contextPath}/login
    fields: email, password, remember ("on" when checked)

  Optional request attributes the controller can set:
    loginError  – i18n key shown above the form (e.g. "err.badCredentials")
    email       – previously typed email, refilled after a failed login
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

<body class="min-h-screen bg-sand font-sans text-ink antialiased" data-title-key="login.pageTitle">
<div class="min-h-screen lg:grid lg:grid-cols-2">

  <!-- ===================== FORM SIDE ===================== -->
  <main class="flex min-h-screen flex-col px-5 py-6 sm:px-10 lg:px-16 xl:px-20">
<%@ include file="/WEB-INF/partials/auth-header.jsp" %>

    <section class="mx-auto flex w-full max-w-md flex-1 flex-col justify-center py-8">
<%@ include file="/WEB-INF/partials/auth-banner.jsp" %>

      <h1 class="hk-h3" data-i18n="login.title"></h1>
      <p class="hk-lead mt-3 !text-[17px]" data-i18n="login.subtitle"></p>

      <hk:alert key="${loginError}" />

      <form id="loginForm" action="${ctx}/login" method="post" novalidate class="mt-8 space-y-5">

        <hk:field id="email" type="email" labelKey="form.email" icon="mail"
                  autocomplete="email" placeholder="name@example.com" value="${email}" />

        <hk:field id="password" type="password" labelKey="form.password" icon="lock"
                  autocomplete="current-password" placeholder="••••••••" passwordToggle="true" />

        <!-- Remember me + forgot password -->
        <div class="flex items-center justify-between text-sm">
          <label class="flex cursor-pointer items-center gap-2 text-[15px] text-ink">
            <input type="checkbox" name="remember" checked class="h-[18px] w-[18px] accent-green">
            <span data-i18n="login.remember"></span>
          </label>
          <a href="${ctx}/forgot-password" class="hk-link text-[15px]" data-i18n="login.forgot"></a>
        </div>

        <hk:submit idleKey="login.submit" loadingKey="login.loading" />
      </form>

      <p class="mt-8 text-center text-[15px] text-ink-2">
        <span data-i18n="login.noAccount"></span>
        <a href="${ctx}/register" class="hk-link hk-link-arrow" data-i18n="login.createOne"></a>
      </p>
    </section>

<%@ include file="/WEB-INF/partials/auth-footer.jsp" %>
  </main>

  <!-- ===================== GREEN PANEL (desktop only) ===================== -->
<%@ include file="/WEB-INF/partials/auth-aside.jsp" %>

</div>
</body>
</html>
