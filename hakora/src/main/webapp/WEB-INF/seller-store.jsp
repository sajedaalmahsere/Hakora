<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Seller – Store profile (GET/POST /seller/store, SellerController.store / updateStore)
  Model: seller, storeForm (StoreForm), cities, and the health certificate values (see the «الشهادة الصحية» box)
  The form is multipart because of the certificate file.
  Buyers see the store name, city and description on the product pages; pickup uses the city + address.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="sellerStore" />
<c:set var="pageTitle" value="ملف المتجر | حاكورة" />
<c:set var="fieldCls" value="h-12 w-full rounded-xl border border-hk-strong bg-white px-3.5 text-base text-hk-ink transition hover:border-hk-mint focus:border-hk-green2 focus:bg-white focus:outline-none focus:ring-4 focus:ring-hk-pale" />
<c:set var="errorCls" value="h-12 w-full rounded-xl border border-hk-danger bg-hk-pink px-3.5 text-base text-hk-ink focus:outline-none focus:ring-4 focus:ring-hk-danger/20" />
<c:set var="areaCls" value="w-full rounded-xl border border-hk-strong bg-white px-3.5 py-3 text-base text-hk-ink transition hover:border-hk-mint focus:border-hk-green2 focus:bg-white focus:outline-none focus:ring-4 focus:ring-hk-pale" />
<c:set var="areaErrorCls" value="w-full rounded-xl border border-hk-danger bg-hk-pink px-3.5 py-3 text-base text-hk-ink focus:outline-none focus:ring-4 focus:ring-hk-danger/20" />
<c:set var="typeCls" value="flex min-h-14 cursor-pointer items-center gap-3 rounded-full border-2 border-hk-divider bg-white px-4 py-3 font-semibold transition hover:border-hk-mint has-[:checked]:border-hk-green has-[:checked]:bg-hk-pale" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/seller-certificate.js" defer></script>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<%-- Full width (no side menu): the seller links are in the header nav, profile + logout in the account menu.
     Title, messages and the form share ONE centred column (max-w-3xl), like the product form. --%>
<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:px-10 lg:pt-10">

  <main class="mx-auto flex w-full min-w-0 max-w-3xl flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header>
      <h1 class="heading text-3xl font-semibold leading-tight text-hk-green">ملف المتجر</h1>
      <p class="mt-1.5 text-hk-muted">هذه المعلومات تظهر للمشترين في صفحات منتجاتك.</p>
    </header>

    <form:form modelAttribute="storeForm" action="${ctx}/seller/store" method="post" enctype="multipart/form-data" novalidate="novalidate"
               cssClass="flex w-full flex-col gap-5 rounded-[24px] bg-white shadow-card p-4 sm:p-6">

      <div class="flex flex-col gap-2">
        <form:label path="businessName" cssClass="text-sm font-semibold">اسم المتجر</form:label>
        <form:input path="businessName" maxlength="100" cssClass="${fieldCls}" cssErrorClass="${errorCls}" />
        <form:errors path="businessName" cssClass="text-sm text-hk-danger" />
      </div>

      <fieldset class="flex flex-col gap-2">
        <legend class="mb-2 text-sm font-semibold">نوع البائع</legend>
        <div class="grid gap-3 sm:grid-cols-2">
          <label class="${typeCls}"><form:radiobutton path="sellerType" value="FARMER" cssClass="h-5 w-5 accent-hk-green" /> مزارع</label>
          <label class="${typeCls}"><form:radiobutton path="sellerType" value="HOME_PRODUCER" cssClass="h-5 w-5 accent-hk-green" /> منتج منزلي</label>
        </div>
        <form:errors path="sellerType" cssClass="text-sm text-hk-danger" />
      </fieldset>

      <%-- Health certificate: REQUIRED for «منتج منزلي» (one per store). js/seller-certificate.js shows / hides the box
           when the type changes. Only the seller and the admin can open the file (never buyers). --%>
      <c:set var="certBinding" value="${requestScope['org.springframework.validation.BindingResult.storeForm']}" />
      <section id="certBox" aria-labelledby="certTitle"
               class="${storeForm.sellerType == 'HOME_PRODUCER' ? 'flex' : 'hidden'} flex-col gap-4 rounded-2xl border border-hk-divider bg-hk-page p-4 sm:p-5">
        <div class="flex flex-col gap-1">
          <h2 id="certTitle" class="flex flex-wrap items-baseline gap-x-2 text-base font-bold text-hk-ink">
            <span data-i18n="seller.cert.title">الشهادة الصحية</span>
            <span class="text-sm font-normal text-hk-danger" data-i18n="seller.cert.required">(إجبارية)</span>
          </h2>
          <p class="text-sm leading-relaxed text-hk-muted" data-i18n="seller.cert.note">ارفع شهادة صحية سارية (من وزارة الصحة أو البلدية). تظهر للمدير فقط ولا تظهر للمشترين.</p>
        </div>
<%@ include file="/WEB-INF/partials/certificate-box.jsp" %>
      </section>

      <div class="grid gap-5 sm:grid-cols-2">
        <div class="flex flex-col gap-2">
          <form:label path="city" cssClass="text-sm font-semibold">المدينة</form:label>
          <form:select path="city" cssClass="${fieldCls}" cssErrorClass="${errorCls}">
            <form:option value="" label="اختر المدينة" />
            <form:options items="${cities}" />
          </form:select>
          <form:errors path="city" cssClass="text-sm text-hk-danger" />
        </div>
        <div class="flex flex-col gap-2">
          <form:label path="address" cssClass="text-sm font-semibold">العنوان <span class="font-normal text-hk-muted">(مكان الاستلام)</span></form:label>
          <form:input path="address" maxlength="255" cssClass="${fieldCls}" cssErrorClass="${errorCls}" />
          <form:errors path="address" cssClass="text-sm text-hk-danger" />
        </div>
      </div>

      <div class="flex flex-col gap-2">
        <form:label path="description" cssClass="text-sm font-semibold">وصف المتجر <span class="font-normal text-hk-muted">(اختياري)</span></form:label>
        <form:textarea path="description" rows="3" maxlength="1000" cssClass="${areaCls}" cssErrorClass="${areaErrorCls}" />
        <form:errors path="description" cssClass="text-sm text-hk-danger" />
      </div>

      <fieldset class="flex flex-col gap-1">
        <legend class="mb-2 text-sm font-semibold">طرق الاستلام التي تقدّمها</legend>
        <label class="flex min-h-11 cursor-pointer items-center gap-3"><form:checkbox path="offersDelivery" cssClass="h-5 w-5 accent-hk-green" /> أوفّر التوصيل</label>
        <label class="flex min-h-11 cursor-pointer items-center gap-3"><form:checkbox path="offersPickup" cssClass="h-5 w-5 accent-hk-green" /> أوفّر الاستلام من عندي</label>
        <form:errors path="offersPickup" cssClass="text-sm text-hk-danger" />
      </fieldset>

      <div class="flex flex-col gap-1 rounded-xl bg-hk-soft px-4 py-3 text-sm">
        <strong>معلومات التواصل</strong>
        <span>الهاتف: <b dir="ltr"><c:out value="${seller.phone}" /></b> · البريد: <b dir="ltr"><c:out value="${seller.email}" /></b></span>
        <a href="${ctx}/seller/profile" class="self-start font-semibold text-hk-green underline underline-offset-4">تعديلها من ملفي الشخصي</a>
      </div>

      <button type="submit" class="min-h-[52px] self-start rounded-full bg-hk-green px-6 text-[15px] font-semibold text-white transition hover:bg-hk-ink">حفظ التغييرات</button>
    </form:form>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>