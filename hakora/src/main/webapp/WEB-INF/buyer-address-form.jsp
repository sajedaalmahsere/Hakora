<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%--
  Buyer – Add / edit address
    GET  /buyer/addresses/new        POST /buyer/addresses        (addressId empty)
    GET  /buyer/addresses/{id}/edit  POST /buyer/addresses/{id}   (addressId set)
  Model: buyer, addressForm (AddressForm), addressId, cities
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="isEdit" value="${not empty addressId}" />
<c:set var="pageTitle" value="${isEdit ? 'تعديل العنوان' : 'عنوان جديد'} | حاكورة" />
<c:set var="fieldCls" value="w-full rounded-xl border border-brand-200 bg-brand-50 px-3.5 text-base text-brand-900 transition hover:border-brand-500/60 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 focus:ring-brand-200" />
<c:set var="errorCls" value="w-full rounded-xl border border-red-400 bg-red-50 px-3.5 text-base text-brand-900 focus:outline-none focus:ring-4 focus:ring-red-200" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
<%@ include file="/WEB-INF/partials/design-fonts.jsp" %>
</head>
<body class="min-h-screen bg-white font-sans text-brand-900 antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:flex-row lg:items-start lg:gap-8 lg:px-10 lg:pt-10">
<%@ include file="/WEB-INF/partials/buyer-menu.jsp" %>

  <main class="flex min-w-0 flex-1 flex-col gap-6">
    <header>
      <h1 class="heading text-3xl font-bold leading-tight text-brand-700">${isEdit ? 'تعديل العنوان' : 'عنوان جديد'}</h1>
      <p class="mt-1.5 text-brand-600/80">اكتب العنوان بوضوح حتى يصل البائع إليك بسهولة.</p>
    </header>

    <c:set var="formAction">${ctx}/buyer/addresses<c:if test="${isEdit}">/${addressId}</c:if></c:set>
    <form:form modelAttribute="addressForm" action="${formAction}" method="post" novalidate="novalidate"
               cssClass="flex max-w-2xl flex-col gap-5 rounded-2xl border border-brand-100 bg-white p-4 sm:p-6">

      <div class="grid gap-5 sm:grid-cols-2">
        <div class="flex flex-col gap-2">
          <form:label path="city" cssClass="text-sm font-semibold">المدينة</form:label>
          <form:select path="city" items="${cities}" cssClass="h-12 ${fieldCls}" cssErrorClass="h-12 ${errorCls}" aria-describedby="city.errors" />
          <form:errors path="city" cssClass="text-sm text-red-700" />
        </div>
        <div class="flex flex-col gap-2">
          <form:label path="street" cssClass="text-sm font-semibold">الشارع</form:label>
          <form:input path="street" maxlength="255" cssClass="h-12 ${fieldCls}" cssErrorClass="h-12 ${errorCls}" aria-describedby="street.errors" />
          <form:errors path="street" cssClass="text-sm text-red-700" />
        </div>
      </div>

      <div class="flex flex-col gap-2">
        <form:label path="details" cssClass="text-sm font-semibold">تفاصيل العنوان</form:label>
        <form:textarea path="details" rows="3" maxlength="255" cssClass="min-h-24 py-2.5 ${fieldCls}" cssErrorClass="min-h-24 py-2.5 ${errorCls}" aria-describedby="detailsHelp details.errors" />
        <span id="detailsHelp" class="text-sm text-brand-600/80">الحي، رقم العمارة، الطابق، ومعلم قريب (10 أحرف على الأقل).</span>
        <form:errors path="details" cssClass="text-sm text-red-700" />
      </div>

      <p class="rounded-xl bg-brand-50 px-3.5 py-2.5 text-sm">
        اسم المستلم ورقم هاتفه يؤخذان من حسابك:
        <strong><c:out value="${buyer.fullName}" /> · <span dir="ltr"><c:out value="${buyer.phone}" /></span></strong>
      </p>

      <div class="flex flex-wrap gap-3">
        <button type="submit" class="h-12 rounded-xl bg-brand-700 px-6 text-[15px] font-semibold text-white transition hover:bg-brand-800">حفظ العنوان</button>
        <a href="${ctx}/buyer/addresses" class="grid h-12 place-items-center rounded-xl border border-brand-700 px-6 text-[15px] font-semibold text-brand-700 transition hover:bg-brand-50">إلغاء</a>
      </div>
    </form:form>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
