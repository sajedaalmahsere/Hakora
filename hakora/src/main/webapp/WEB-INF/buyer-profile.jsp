<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%--
  Buyer – My profile «ملفي الشخصي» (GET/POST /buyer/profile, BuyerController.profile / updateProfile)
  Design: "Buyer dashboard · Desktop" – profile

  Model:
    buyer       – the signed-in User (role BUYER), as saved in the database
    profileForm – ProfileForm (fullName, phone); after a validation error it holds what the buyer typed
    buyerTab    – "profile" (active menu item)

  The email is shown read-only: it is the login and is never changed here.
  «تراجع» reloads the page, which shows the saved values again (works without JavaScript).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="ملفي الشخصي | حاكورة" />
<c:set var="headingCls" value="font-semibold text-hk-ink" />
<c:set var="fieldCls" value="h-12 w-full rounded-xl border border-hk-strong bg-white px-3.5 text-base text-hk-text transition focus:border-hk-green focus:outline-none focus:ring-2 focus:ring-hk-mint" />
<c:set var="errorCls" value="h-12 w-full rounded-xl border border-hk-danger bg-white px-3.5 text-base text-hk-text focus:outline-none focus:ring-2 focus:ring-hk-danger/30" />
<c:set var="errorTextCls" value="text-sm font-medium text-hk-danger" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-[1280px] flex-col gap-6 px-5 pb-16 pt-6 md:px-10 lg:flex-row lg:items-start lg:gap-8 lg:px-20 lg:pt-10">
<%@ include file="/WEB-INF/partials/buyer-menu.jsp" %>

  <%-- Centred column (max-w-2xl) in the space next to the menu: mx-auto shares the free space on both sides --%>
  <main class="mx-auto flex w-full min-w-0 max-w-2xl flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header>
      <h1 class="${headingCls} text-3xl leading-tight">ملفي الشخصي</h1>
      <p class="mt-1.5 text-hk-muted">بياناتك الشخصية كما تظهر للبائعين عند الطلب.</p>
    </header>

    <form:form modelAttribute="profileForm" action="${ctx}/buyer/profile" method="post" novalidate="novalidate"
               cssClass="flex w-full flex-col gap-5 rounded-[24px] bg-white shadow-card p-5 sm:p-6">

      <!-- Avatar + saved name + role -->
      <div class="flex items-center gap-4 border-b border-hk-divider pb-5">
        <span class="grid h-14 w-14 shrink-0 place-items-center rounded-full bg-hk-green text-xl font-semibold text-white" aria-hidden="true"><c:out value="${buyer.fullName.substring(0, 1)}" /></span>
        <div class="flex min-w-0 flex-col gap-1">
          <span class="truncate text-lg font-semibold"><c:out value="${buyer.fullName}" /></span>
          <span class="self-start rounded-full bg-hk-pale px-3 text-[13px] font-semibold leading-7 text-hk-ink">مشترٍ</span>
        </div>
      </div>

      <div class="grid gap-5 sm:grid-cols-2">
        <div class="flex flex-col gap-2 sm:col-span-2">
          <form:label path="fullName" cssClass="text-sm font-semibold">الاسم الكامل</form:label>
          <form:input path="fullName" autocomplete="name" dir="auto" maxlength="100" cssClass="${fieldCls}" cssErrorClass="${errorCls}" aria-describedby="fullName.errors" />
          <form:errors path="fullName" cssClass="${errorTextCls}" />
        </div>

        <div class="flex flex-col gap-2">
          <label for="email" class="text-sm font-semibold">البريد الإلكتروني</label>
          <input id="email" type="email" value="<c:out value='${buyer.email}'/>" readonly dir="ltr" aria-describedby="emailHelp"
                 class="min-h-[52px] w-full cursor-not-allowed rounded-full border border-hk-divider bg-hk-soft px-3.5 text-start text-hk-muted">
          <span id="emailHelp" class="text-sm text-hk-muted">لا يمكن تغيير البريد الإلكتروني.</span>
        </div>

        <div class="flex flex-col gap-2">
          <form:label path="phone" cssClass="text-sm font-semibold">رقم الهاتف</form:label>
          <form:input path="phone" type="tel" autocomplete="tel" dir="ltr" maxlength="20" placeholder="0599123456"
                      cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" aria-describedby="phone.errors" />
          <form:errors path="phone" cssClass="${errorTextCls}" />
        </div>
      </div>

      <div class="flex flex-wrap gap-3">
        <button type="submit" class="min-h-[52px] rounded-full bg-hk-green px-6 text-base font-semibold text-white transition hover:bg-hk-ink">حفظ التغييرات</button>
        <a href="${ctx}/buyer/profile" class="grid min-h-[52px] place-items-center rounded-full border border-hk-strong bg-white px-6 text-base font-semibold text-hk-ink transition hover:bg-hk-soft">تراجع</a>
      </div>
    </form:form>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
