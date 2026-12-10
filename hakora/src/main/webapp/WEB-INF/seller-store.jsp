<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%--
  Seller – Store profile (GET/POST /seller/store, SellerController.store / updateStore)
  Model: seller, storeForm (StoreForm), cities
  Buyers see the store name, city and description on the product pages; pickup uses the city + address.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="ملف المتجر | حاكورة" />
<c:set var="fieldCls" value="h-12 w-full rounded-xl border border-brand-200 bg-brand-50 px-3.5 text-base text-brand-900 transition hover:border-brand-500/60 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 focus:ring-brand-200" />
<c:set var="errorCls" value="h-12 w-full rounded-xl border border-red-400 bg-red-50 px-3.5 text-base text-brand-900 focus:outline-none focus:ring-4 focus:ring-red-200" />
<c:set var="areaCls" value="w-full rounded-xl border border-brand-200 bg-brand-50 px-3.5 py-3 text-base text-brand-900 transition hover:border-brand-500/60 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 focus:ring-brand-200" />
<c:set var="areaErrorCls" value="w-full rounded-xl border border-red-400 bg-red-50 px-3.5 py-3 text-base text-brand-900 focus:outline-none focus:ring-4 focus:ring-red-200" />
<c:set var="typeCls" value="flex min-h-14 cursor-pointer items-center gap-3 rounded-xl border-2 border-brand-100 bg-white px-4 py-3 font-semibold transition hover:border-brand-500/60 has-[:checked]:border-brand-700 has-[:checked]:bg-brand-100" />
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
      <h1 class="heading text-3xl font-bold leading-tight text-brand-700">ملف المتجر</h1>
      <p class="mt-1.5 text-brand-600/80">هذه المعلومات تظهر للمشترين في صفحات منتجاتك.</p>
    </header>

    <form:form modelAttribute="storeForm" action="${ctx}/seller/store" method="post" novalidate="novalidate"
               cssClass="flex max-w-3xl flex-col gap-5 rounded-2xl border border-brand-100 bg-white p-4 sm:p-6">

      <div class="flex flex-col gap-2">
        <form:label path="businessName" cssClass="text-sm font-semibold">اسم المتجر</form:label>
        <form:input path="businessName" maxlength="100" cssClass="${fieldCls}" cssErrorClass="${errorCls}" />
        <form:errors path="businessName" cssClass="text-sm text-red-700" />
      </div>

      <fieldset class="flex flex-col gap-2">
        <legend class="mb-2 text-sm font-semibold">نوع البائع</legend>
        <div class="grid gap-3 sm:grid-cols-2">
          <label class="${typeCls}"><form:radiobutton path="sellerType" value="FARMER" cssClass="h-5 w-5 accent-brand-700" /> مزارع</label>
          <label class="${typeCls}"><form:radiobutton path="sellerType" value="HOME_PRODUCER" cssClass="h-5 w-5 accent-brand-700" /> منتج منزلي</label>
        </div>
        <form:errors path="sellerType" cssClass="text-sm text-red-700" />
      </fieldset>

      <div class="grid gap-5 sm:grid-cols-2">
        <div class="flex flex-col gap-2">
          <form:label path="city" cssClass="text-sm font-semibold">المدينة</form:label>
          <form:select path="city" cssClass="${fieldCls}" cssErrorClass="${errorCls}">
            <form:option value="" label="اختر المدينة" />
            <form:options items="${cities}" />
          </form:select>
          <form:errors path="city" cssClass="text-sm text-red-700" />
        </div>
        <div class="flex flex-col gap-2">
          <form:label path="address" cssClass="text-sm font-semibold">العنوان <span class="font-normal text-brand-600/80">(مكان الاستلام)</span></form:label>
          <form:input path="address" maxlength="255" cssClass="${fieldCls}" cssErrorClass="${errorCls}" />
          <form:errors path="address" cssClass="text-sm text-red-700" />
        </div>
      </div>

      <div class="flex flex-col gap-2">
        <form:label path="description" cssClass="text-sm font-semibold">وصف المتجر <span class="font-normal text-brand-600/80">(اختياري)</span></form:label>
        <form:textarea path="description" rows="3" maxlength="1000" cssClass="${areaCls}" cssErrorClass="${areaErrorCls}" />
        <form:errors path="description" cssClass="text-sm text-red-700" />
      </div>

      <fieldset class="flex flex-col gap-1">
        <legend class="mb-2 text-sm font-semibold">طرق الاستلام التي تقدّمها</legend>
        <label class="flex min-h-11 cursor-pointer items-center gap-3"><form:checkbox path="offersDelivery" cssClass="h-5 w-5 accent-brand-700" /> أوفّر التوصيل</label>
        <label class="flex min-h-11 cursor-pointer items-center gap-3"><form:checkbox path="offersPickup" cssClass="h-5 w-5 accent-brand-700" /> أوفّر الاستلام من عندي</label>
        <form:errors path="offersPickup" cssClass="text-sm text-red-700" />
      </fieldset>

      <div class="flex flex-col gap-1 rounded-xl bg-brand-50 px-4 py-3 text-sm">
        <strong>معلومات التواصل</strong>
        <span>الهاتف: <b dir="ltr"><c:out value="${seller.phone}" /></b> · البريد: <b dir="ltr"><c:out value="${seller.email}" /></b></span>
        <a href="${ctx}/seller/profile" class="self-start font-semibold text-brand-700 underline underline-offset-4">تعديلها من ملفي الشخصي</a>
      </div>

      <button type="submit" class="h-12 self-start rounded-xl bg-brand-700 px-6 text-[15px] font-semibold text-white transition hover:bg-brand-800">حفظ التغييرات</button>
    </form:form>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>