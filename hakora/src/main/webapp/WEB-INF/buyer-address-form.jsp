<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%--
  Buyer – Add / edit address
    GET  /buyer/addresses/new        POST /buyer/addresses        (addressId empty)
    GET  /buyer/addresses/{id}/edit  POST /buyer/addresses/{id}   (addressId set, only the buyer's own)
  Model: buyer, addressForm (AddressForm), addressId, cities, buyerTab = "addresses"

  Validation is on the server (AddressForm + city must be in AddressService.CITIES);
  the page shows the messages under each field and keeps what the buyer typed.
  Editing is safe for old orders: they keep their own copy of the address.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="isEdit" value="${not empty addressId}" />
<c:set var="pageTitle" value="${isEdit ? 'تعديل العنوان' : 'إضافة عنوان'} | حاكورة" />
<c:set var="headingCls" value="font-semibold text-hk-ink" />
<c:set var="fieldCls" value="w-full rounded-xl border border-hk-divider bg-white px-3.5 text-base text-hk-text placeholder:text-hk-muted/60 transition focus:border-hk-green focus:outline-none focus:ring-2 focus:ring-hk-mint" />
<c:set var="errorCls" value="w-full rounded-xl border border-hk-danger bg-white px-3.5 text-base text-hk-text placeholder:text-hk-muted/60 focus:outline-none focus:ring-2 focus:ring-hk-danger/30" />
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
    <header>
      <h1 class="${headingCls} text-3xl leading-tight">${isEdit ? 'تعديل العنوان' : 'إضافة عنوان'}</h1>
    </header>

    <c:set var="formAction">${ctx}/buyer/addresses<c:if test="${isEdit}">/${addressId}</c:if></c:set>
    <form:form modelAttribute="addressForm" action="${formAction}" method="post" novalidate="novalidate"
               cssClass="flex w-full flex-col gap-5 rounded-[24px] bg-white shadow-card p-5 sm:p-6">

      <div class="grid gap-5 sm:grid-cols-2">
        <div class="flex flex-col gap-2">
          <form:label path="city" cssClass="text-sm font-semibold">المدينة</form:label>
          <form:select path="city" cssClass="h-12 ${fieldCls}" cssErrorClass="h-12 ${errorCls}" aria-describedby="city.errors">
            <form:option value="">اختر المدينة</form:option>
            <form:options items="${cities}" />
          </form:select>
          <form:errors path="city" cssClass="${errorTextCls}" />
        </div>
        <div class="flex flex-col gap-2">
          <form:label path="street" cssClass="text-sm font-semibold">الشارع</form:label>
          <form:input path="street" maxlength="255" placeholder="مثال: شارع رفيديا" autocomplete="address-line1"
                      cssClass="h-12 ${fieldCls}" cssErrorClass="h-12 ${errorCls}" aria-describedby="street.errors" />
          <form:errors path="street" cssClass="${errorTextCls}" />
        </div>
      </div>

      <div class="flex flex-col gap-2">
        <form:label path="details" cssClass="text-sm font-semibold">تفاصيل العنوان</form:label>
        <form:textarea path="details" rows="3" maxlength="255" placeholder="مثال: حي المخفية، بناية 12، الطابق 3، بجانب الصيدلية"
                       cssClass="min-h-24 py-2.5 ${fieldCls}" cssErrorClass="min-h-24 py-2.5 ${errorCls}" aria-describedby="details.errors" />
        <form:errors path="details" cssClass="${errorTextCls}" />
      </div>

      <p class="rounded-xl bg-hk-soft px-3.5 py-2.5 text-sm">
        المستلم: <strong><c:out value="${buyer.fullName}" /> · <span dir="ltr"><c:out value="${buyer.phone}" /></span></strong>
      </p>

      <div class="flex flex-wrap gap-3">
        <button type="submit" class="min-h-[52px] rounded-full bg-hk-green px-6 text-base font-semibold text-white transition hover:bg-hk-ink">حفظ العنوان</button>
        <a href="${ctx}/buyer/addresses" class="grid min-h-[52px] place-items-center rounded-full border border-hk-strong bg-white px-6 text-base font-semibold text-hk-ink transition hover:bg-hk-soft">إلغاء</a>
      </div>
    </form:form>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
