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
<body class="min-h-screen bg-white font-sans text-brand-900 antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-xl flex-col items-center px-5 py-20 text-center sm:py-28">
  <span class="grid h-16 w-16 place-items-center rounded-2xl bg-brand-50 text-brand-700" aria-hidden="true">
    <svg class="h-8 w-8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
      <rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>
    </svg>
  </span>
  <h1 class="heading mt-6 text-3xl font-bold text-brand-900">لا يمكنك فتح هذه الصفحة</h1>
  <p class="mt-3 text-base leading-relaxed text-brand-600/80">هذه الصفحة مخصّصة لنوع حساب آخر (مشترٍ أو بائع).</p>
  <div class="mt-8 flex flex-wrap justify-center gap-3">
    <a href="${ctx}/dashboard" class="flex h-11 items-center rounded-xl bg-brand-700 px-5 text-[15px] font-semibold text-white transition hover:bg-brand-800">لوحة التحكم</a>
    <a href="${ctx}/" class="flex h-11 items-center rounded-xl border border-brand-700 px-5 text-[15px] font-semibold text-brand-700 transition hover:bg-brand-50">الصفحة الرئيسية</a>
  </div>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
