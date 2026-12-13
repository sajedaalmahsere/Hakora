<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%--
  Seller – My profile (GET/POST /seller/profile, SellerController.profile / updateProfile)
  Model: seller, profileForm (ProfileForm: fullName, phone). The email is shown read-only.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="ملفي الشخصي | حاكورة" />
<c:set var="fieldCls" value="h-12 w-full rounded-xl border border-hk-strong bg-white px-3.5 text-base text-hk-ink transition hover:border-hk-mint focus:border-hk-green2 focus:bg-white focus:outline-none focus:ring-4 focus:ring-hk-pale" />
<c:set var="errorCls" value="h-12 w-full rounded-xl border border-hk-danger bg-hk-pink px-3.5 text-base text-hk-ink focus:outline-none focus:ring-4 focus:ring-hk-danger/20" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<%-- Full width (no side menu): the seller links are in the header nav, profile + logout in the account menu.
     Title, messages and the form share ONE centred column (max-w-xl). --%>
<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:px-10 lg:pt-10">

  <main class="mx-auto flex w-full min-w-0 max-w-xl flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header>
      <div class="flex flex-wrap items-center gap-3">
        <h1 class="heading text-3xl font-semibold leading-tight text-hk-green">ملفي الشخصي</h1>
        <span class="rounded-full bg-hk-honey px-3 text-xs font-semibold leading-6 text-hk-ink">بائع</span>
      </div>
      <p class="mt-1.5 text-hk-muted">يظهر اسمك ورقم هاتفك للمشتري مع كل طلب.</p>
    </header>

    <form:form modelAttribute="profileForm" action="${ctx}/seller/profile" method="post" novalidate="novalidate"
               cssClass="flex w-full flex-col gap-5 rounded-[24px] bg-white shadow-card p-4 sm:p-6">
      <div class="flex flex-col gap-2">
        <form:label path="fullName" cssClass="text-sm font-semibold">الاسم الكامل</form:label>
        <form:input path="fullName" autocomplete="name" dir="auto" maxlength="100" cssClass="${fieldCls}" cssErrorClass="${errorCls}" aria-describedby="fullName.errors" />
        <form:errors path="fullName" cssClass="text-sm text-hk-danger" />
      </div>

      <div class="flex flex-col gap-2">
        <label for="email" class="text-sm font-semibold">البريد الإلكتروني</label>
        <input id="email" type="email" value="<c:out value='${seller.email}'/>" readonly dir="ltr" aria-describedby="emailHelp"
               class="h-12 w-full cursor-not-allowed rounded-xl border border-hk-divider bg-hk-pale/50 px-3.5 text-start text-hk-green2">
        <span id="emailHelp" class="text-sm text-hk-muted">لا يمكن تغيير البريد الإلكتروني.</span>
      </div>

      <div class="flex flex-col gap-2">
        <form:label path="phone" cssClass="text-sm font-semibold">رقم الهاتف</form:label>
        <form:input path="phone" type="tel" autocomplete="tel" dir="ltr" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" aria-describedby="phone.errors" />
        <form:errors path="phone" cssClass="text-sm text-hk-danger" />
      </div>

      <button type="submit" class="min-h-[52px] self-start rounded-full bg-hk-green px-6 text-[15px] font-semibold text-white transition hover:bg-hk-ink">حفظ التغييرات</button>
    </form:form>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>