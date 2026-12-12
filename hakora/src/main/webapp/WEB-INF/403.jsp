<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Hakora – "No access" page (HTTP 403).

  Shown by Spring Security (SecurityConfig: accessDeniedPage("/WEB-INF/403.jsp")) when a signed-in user
  opens a page of the other role, e.g. a buyer opens /seller/... or a seller opens /cart.
  It has no URL of its own: Spring forwards to this file directly.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="لا يمكنك فتح هذه الصفحة | حاكورة" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-xl flex-col items-center px-5 py-20 text-center sm:py-28">
  <span class="grid h-16 w-16 place-items-center rounded-full bg-hk-pale text-hk-green" aria-hidden="true">
    <svg class="h-8 w-8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
      <rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>
    </svg>
  </span>
  <h1 class="heading mt-6 text-[32px] font-semibold text-hk-ink">لا يمكنك فتح هذه الصفحة</h1>
  <p class="mt-3 text-base leading-relaxed text-hk-muted">هذه الصفحة مخصّصة لنوع حساب آخر (مشترٍ أو بائع).</p>
  <div class="mt-8 flex flex-wrap justify-center gap-3">
    <a href="${ctx}/dashboard" class="hk-btn hk-btn-primary px-6 text-[15px]">لوحة التحكم</a>
    <a href="${ctx}/" class="hk-btn hk-btn-secondary px-6 text-[15px]">الصفحة الرئيسية</a>
  </div>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
