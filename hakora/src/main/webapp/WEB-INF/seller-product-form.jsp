<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%--
  Seller – Add / edit a product
    GET  /seller/products/new          -> new (productId is empty)
    POST /seller/products              -> create
    GET  /seller/products/{id}/edit    -> edit
    POST /seller/products/{id}         -> update
  Model: seller, productForm (ProductForm), productId (null when new), units, categories
  The image is a web link (imageUrl); there is no file upload yet.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="isNew" value="${empty productId}" />
<c:set var="pageTitle" value="${isNew ? 'إضافة منتج' : 'تعديل المنتج'} | حاكورة" />
<c:set var="fieldCls" value="h-12 w-full rounded-xl border border-brand-200 bg-brand-50 px-3.5 text-base text-brand-900 transition hover:border-brand-500/60 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 focus:ring-brand-200" />
<c:set var="errorCls" value="h-12 w-full rounded-xl border border-red-400 bg-red-50 px-3.5 text-base text-brand-900 focus:outline-none focus:ring-4 focus:ring-red-200" />
<c:set var="areaCls" value="w-full rounded-xl border border-brand-200 bg-brand-50 px-3.5 py-3 text-base text-brand-900 transition hover:border-brand-500/60 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 focus:ring-brand-200" />
<c:set var="areaErrorCls" value="w-full rounded-xl border border-red-400 bg-red-50 px-3.5 py-3 text-base text-brand-900 focus:outline-none focus:ring-4 focus:ring-red-200" />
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
    <header>
      <h1 class="heading text-3xl font-bold leading-tight text-brand-700">${isNew ? 'إضافة منتج جديد' : 'تعديل المنتج'}</h1>
      <p class="mt-1.5 text-brand-600/80">الحقول المعلّمة بـ <span class="text-red-700">*</span> مطلوبة.</p>
    </header>

    <form:form modelAttribute="productForm" action="${ctx}/seller/products${isNew ? '' : '/'.concat(productId)}" method="post" novalidate="novalidate"
               cssClass="flex max-w-3xl flex-col gap-5 rounded-2xl border border-brand-100 bg-white p-4 sm:p-6">

      <div class="flex flex-col gap-2">
        <form:label path="name" cssClass="text-sm font-semibold">اسم المنتج <span class="text-red-700">*</span></form:label>
        <form:input path="name" maxlength="100" placeholder="مثال: مكدوس بيتي" cssClass="${fieldCls}" cssErrorClass="${errorCls}" />
        <form:errors path="name" cssClass="text-sm text-red-700" />
      </div>

      <div class="flex flex-col gap-2">
        <form:label path="description" cssClass="text-sm font-semibold">الوصف <span class="text-red-700">*</span></form:label>
        <form:textarea path="description" rows="4" maxlength="1000" placeholder="صف المنتج: المكونات، الحجم أو الوزن، طريقة التحضير…" cssClass="${areaCls}" cssErrorClass="${areaErrorCls}" />
        <form:errors path="description" cssClass="text-sm text-red-700" />
      </div>

      <div class="grid gap-5 sm:grid-cols-2">
        <div class="flex flex-col gap-2">
          <form:label path="categoryId" cssClass="text-sm font-semibold">الفئة <span class="text-red-700">*</span></form:label>
          <form:select path="categoryId" cssClass="${fieldCls}" cssErrorClass="${errorCls}">
            <form:option value="" label="اختر الفئة" />
            <form:options items="${categories}" itemValue="id" itemLabel="name" />
          </form:select>
          <form:errors path="categoryId" cssClass="text-sm text-red-700" />
        </div>

        <div class="flex flex-col gap-2">
          <form:label path="unit" cssClass="text-sm font-semibold">الوحدة <span class="text-red-700">*</span></form:label>
          <form:select path="unit" cssClass="${fieldCls}" cssErrorClass="${errorCls}">
            <form:option value="" label="اختر الوحدة" />
            <form:options items="${units}" />
          </form:select>
          <form:errors path="unit" cssClass="text-sm text-red-700" />
        </div>

        <div class="flex flex-col gap-2">
          <form:label path="price" cssClass="text-sm font-semibold">السعر (₪) <span class="text-red-700">*</span></form:label>
          <form:input path="price" type="number" min="0" step="0.5" inputmode="decimal" dir="ltr" placeholder="0" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
          <form:errors path="price" cssClass="text-sm text-red-700" />
        </div>

        <div class="flex flex-col gap-2">
          <form:label path="quantity" cssClass="text-sm font-semibold">الكمية المتوفرة <span class="text-red-700">*</span></form:label>
          <form:input path="quantity" type="number" min="0" step="1" inputmode="numeric" dir="ltr" placeholder="0" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
          <form:errors path="quantity" cssClass="text-sm text-red-700" />
        </div>

        <div class="flex flex-col gap-2">
          <form:label path="productionDate" cssClass="text-sm font-semibold">تاريخ الإنتاج أو القطاف <span class="font-normal text-brand-600/80">(اختياري)</span></form:label>
          <form:input path="productionDate" type="date" dir="ltr" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
          <form:errors path="productionDate" cssClass="text-sm text-red-700" />
        </div>
      </div>

      <div class="flex flex-col gap-2">
        <form:label path="imageUrl" cssClass="text-sm font-semibold">رابط صورة المنتج <span class="font-normal text-brand-600/80">(اختياري)</span></form:label>
        <form:input path="imageUrl" type="url" dir="ltr" maxlength="500" placeholder="https://..." cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
        <span class="text-sm text-brand-600/80">الصق رابط صورة موجودة على الإنترنت. إذا تركته فارغاً تظهر أيقونة بدل الصورة.</span>
        <form:errors path="imageUrl" cssClass="text-sm text-red-700" />
      </div>

      <label class="flex cursor-pointer items-center gap-3 rounded-xl bg-brand-50 px-4 py-3.5">
        <form:checkbox path="availability" cssClass="h-5 w-5 accent-brand-700" />
        <span class="flex flex-col">
          <span class="font-semibold">متاح للبيع</span>
          <span class="text-sm text-brand-600/80">عند إيقافه يختفي المنتج من المتجر دون حذفه.</span>
        </span>
      </label>

      <div class="flex flex-wrap gap-3">
        <button type="submit" class="h-12 rounded-xl bg-brand-700 px-7 text-base font-semibold text-white transition hover:bg-brand-800">${isNew ? 'نشر المنتج' : 'حفظ التعديلات'}</button>
        <a href="${ctx}/seller/products" class="grid h-12 place-items-center rounded-xl border border-brand-700 bg-white px-5 text-[15px] font-semibold text-brand-700 transition hover:bg-brand-50">إلغاء</a>
      </div>
    </form:form>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>