<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Hakora – "Not found" page (HTTP 404), same look as 403.jsp.
  Returned by AdminController for /admin/users/{id} and /admin/sellers/{id} when the id doesn't exist
  (or is an admin account). The controller sets the status 404 itself.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="الصفحة غير موجودة | حاكورة" />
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
      <circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/><path d="M8.5 11h5"/>
    </svg>
  </span>
  <h1 class="heading mt-6 text-[32px] font-semibold text-hk-ink" data-i18n="notFound.title">الصفحة غير موجودة</h1>
  <p class="mt-3 text-base leading-relaxed text-hk-muted" data-i18n="notFound.text">لم نجد ما تبحث عنه. ربما الرابط قديم أو غير صحيح.</p>
  <div class="mt-8 flex flex-wrap justify-center gap-3">
    <a href="${ctx}/dashboard" class="hk-btn hk-btn-primary px-6 text-[15px]" data-i18n="notFound.dashboard">لوحة التحكم</a>
    <a href="${ctx}/" class="hk-btn hk-btn-secondary px-6 text-[15px]" data-i18n="notFound.home">الصفحة الرئيسية</a>
  </div>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
