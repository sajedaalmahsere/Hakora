<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%--
  Seller – My profile (GET/POST /seller/profile, SellerController.profile / updateProfile)
  Model: seller, profileForm (ProfileForm: fullName, phone). The email is shown read-only.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="ملفي الشخصي | حاكورة" />
<c:set var="fieldCls" value="h-12 w-full rounded-xl border border-brand-200 bg-brand-50 px-3.5 text-base text-brand-900 transition hover:border-brand-500/60 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 focus:ring-brand-200" />
<c:set var="errorCls" value="h-12 w-full rounded-xl border border-red-400 bg-red-50 px-3.5 text-base text-brand-900 focus:outline-none focus:ring-4 focus:ring-red-200" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-white font-sans text-brand-900 antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:flex-row lg:items-start lg:gap-8 lg:px-10 lg:pt-10">
<%@ include file="/WEB-INF/partials/seller-menu.jsp" %>

  <main class="flex min-w-0 flex-1 flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header>
      <div class="flex flex-wrap items-center gap-3">
        <h1 class="heading text-3xl font-bold leading-tight text-brand-700">ملفي الشخصي</h1>
        <span class="rounded-md bg-amber-300 px-2.5 text-xs font-bold leading-6 text-brand-900">بائع</span>
      </div>
      <p class="mt-1.5 text-brand-600/80">يظهر اسمك ورقم هاتفك للمشتري مع كل طلب.</p>
    </header>

    <form:form modelAttribute="profileForm" action="${ctx}/seller/profile" method="post" novalidate="novalidate"
               cssClass="flex max-w-xl flex-col gap-5 rounded-2xl border border-brand-100 bg-white p-4 sm:p-6">
      <div class="flex flex-col gap-2">
        <form:label path="fullName" cssClass="text-sm font-semibold">الاسم الكامل</form:label>
        <form:input path="fullName" autocomplete="name" dir="auto" maxlength="100" cssClass="${fieldCls}" cssErrorClass="${errorCls}" aria-describedby="fullName.errors" />
        <form:errors path="fullName" cssClass="text-sm text-red-700" />
      </div>

      <div class="flex flex-col gap-2">
        <label for="email" class="text-sm font-semibold">البريد الإلكتروني</label>
        <input id="email" type="email" value="<c:out value='${seller.email}'/>" readonly dir="ltr" aria-describedby="emailHelp"
               class="h-12 w-full cursor-not-allowed rounded-xl border border-brand-100 bg-brand-100/50 px-3.5 text-start text-brand-600">
        <span id="emailHelp" class="text-sm text-brand-600/80">لا يمكن تغيير البريد الإلكتروني.</span>
      </div>

      <div class="flex flex-col gap-2">
        <form:label path="phone" cssClass="text-sm font-semibold">رقم الهاتف</form:label>
        <form:input path="phone" type="tel" autocomplete="tel" dir="ltr" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" aria-describedby="phone.errors" />
        <form:errors path="phone" cssClass="text-sm text-red-700" />
      </div>

      <button type="submit" class="h-12 self-start rounded-xl bg-brand-700 px-6 text-[15px] font-semibold text-white transition hover:bg-brand-800">حفظ التغييرات</button>
    </form:form>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>