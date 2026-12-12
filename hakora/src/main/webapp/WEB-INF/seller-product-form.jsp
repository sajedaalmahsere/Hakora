<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%--
  Seller – Add / edit a product
    GET  /seller/products/new          -> new (productId is empty)
    POST /seller/products              -> create
    GET  /seller/products/{id}/edit    -> edit
    POST /seller/products/{id}         -> update
  Model: seller, productForm (ProductForm), productId (null when new), units, categories,
         currentImageUrl (the saved image, edit page only), chooseImageAgain (a file was chosen but the form had errors)
  The image is uploaded as a file (multipart/form-data, field "imageFile"); the server saves it and stores
  its address in Product.imageUrl. Preview / change / remove: js/product-image.js
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="sellerProducts" />
<c:set var="isNew" value="${empty productId}" />
<c:set var="pageTitle" value="${isNew ? 'إضافة منتج' : 'تعديل المنتج'} | حاكورة" />
<c:set var="fieldCls" value="h-12 w-full rounded-xl border border-hk-strong bg-white px-3.5 text-base text-hk-ink transition hover:border-hk-mint focus:border-hk-green2 focus:bg-white focus:outline-none focus:ring-4 focus:ring-hk-pale" />
<c:set var="errorCls" value="h-12 w-full rounded-xl border border-hk-danger bg-hk-pink px-3.5 text-base text-hk-ink focus:outline-none focus:ring-4 focus:ring-hk-danger/20" />
<c:set var="areaCls" value="w-full rounded-xl border border-hk-strong bg-white px-3.5 py-3 text-base text-hk-ink transition hover:border-hk-mint focus:border-hk-green2 focus:bg-white focus:outline-none focus:ring-4 focus:ring-hk-pale" />
<c:set var="areaErrorCls" value="w-full rounded-xl border border-hk-danger bg-hk-pink px-3.5 py-3 text-base text-hk-ink focus:outline-none focus:ring-4 focus:ring-hk-danger/20" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/product-image.js" defer></script>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<%-- Full width (no side menu): the seller links are in the header nav, profile + logout in the account menu --%>
<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:px-10 lg:pt-10">

  <main class="flex min-w-0 flex-1 flex-col gap-6">
    <header>
      <h1 class="heading text-3xl font-semibold leading-tight text-hk-green">${isNew ? 'إضافة منتج جديد' : 'تعديل المنتج'}</h1>
      <p class="mt-1.5 text-hk-muted">الحقول المعلّمة بـ <span class="text-hk-danger">*</span> مطلوبة.</p>
    </header>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <%-- enctype="multipart/form-data" is required: without it the browser sends only the file NAME, not the file. --%>
    <form:form modelAttribute="productForm" action="${ctx}/seller/products${isNew ? '' : '/'.concat(productId)}" method="post" enctype="multipart/form-data" novalidate="novalidate"
               cssClass="flex max-w-3xl flex-col gap-5 rounded-[24px] bg-white shadow-card p-4 sm:p-6">

      <div class="flex flex-col gap-2">
        <form:label path="name" cssClass="text-sm font-semibold">اسم المنتج <span class="text-hk-danger">*</span></form:label>
        <form:input path="name" maxlength="100" placeholder="مثال: مكدوس بيتي" cssClass="${fieldCls}" cssErrorClass="${errorCls}" />
        <form:errors path="name" cssClass="text-sm text-hk-danger" />
      </div>

      <div class="flex flex-col gap-2">
        <form:label path="description" cssClass="text-sm font-semibold">الوصف <span class="text-hk-danger">*</span></form:label>
        <form:textarea path="description" rows="4" maxlength="1000" placeholder="صف المنتج: المكونات، الحجم أو الوزن، طريقة التحضير…" cssClass="${areaCls}" cssErrorClass="${areaErrorCls}" />
        <form:errors path="description" cssClass="text-sm text-hk-danger" />
      </div>

      <div class="grid gap-5 sm:grid-cols-2">
        <div class="flex flex-col gap-2">
          <form:label path="categoryId" cssClass="text-sm font-semibold">الفئة <span class="text-hk-danger">*</span></form:label>
          <form:select path="categoryId" cssClass="${fieldCls}" cssErrorClass="${errorCls}">
            <form:option value="" label="اختر الفئة" />
            <form:options items="${categories}" itemValue="id" itemLabel="name" />
          </form:select>
          <form:errors path="categoryId" cssClass="text-sm text-hk-danger" />
        </div>

        <div class="flex flex-col gap-2">
          <form:label path="unit" cssClass="text-sm font-semibold">الوحدة <span class="text-hk-danger">*</span></form:label>
          <form:select path="unit" cssClass="${fieldCls}" cssErrorClass="${errorCls}">
            <form:option value="" label="اختر الوحدة" />
            <form:options items="${units}" />
          </form:select>
          <form:errors path="unit" cssClass="text-sm text-hk-danger" />
        </div>

        <div class="flex flex-col gap-2">
          <form:label path="price" cssClass="text-sm font-semibold">السعر (₪) <span class="text-hk-danger">*</span></form:label>
          <form:input path="price" type="number" min="0" step="0.5" inputmode="decimal" dir="ltr" placeholder="0" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
          <form:errors path="price" cssClass="text-sm text-hk-danger" />
        </div>

        <div class="flex flex-col gap-2">
          <form:label path="quantity" cssClass="text-sm font-semibold">الكمية المتوفرة <span class="text-hk-danger">*</span></form:label>
          <form:input path="quantity" type="number" min="0" step="1" inputmode="numeric" dir="ltr" placeholder="0" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
          <form:errors path="quantity" cssClass="text-sm text-hk-danger" />
        </div>

        <div class="flex flex-col gap-2">
          <form:label path="productionDate" cssClass="text-sm font-semibold">تاريخ الإنتاج أو القطاف <span class="font-normal text-hk-muted">(اختياري)</span></form:label>
          <form:input path="productionDate" type="date" dir="ltr" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
          <form:errors path="productionDate" cssClass="text-sm text-hk-danger" />
        </div>
      </div>

      <%-- Product image. showCurrent = there is a saved image and the seller has not removed it. --%>
      <c:set var="showCurrent" value="${not empty currentImageUrl and not productForm.removeImage}" />
      <c:set var="imageHasError" value="${requestScope['org.springframework.validation.BindingResult.productForm'].hasFieldErrors('imageFile')}" />
      <div class="flex flex-col gap-2">
        <label for="imageFile" class="text-sm font-semibold">صورة المنتج <span class="font-normal text-hk-muted">(اختياري)</span></label>

        <%-- The real file input is visually hidden; the dashed box below is its clickable label. --%>
        <input type="file" id="imageFile" name="imageFile" class="peer sr-only"
               accept=".jpg,.jpeg,.png,.webp,image/jpeg,image/png,image/webp"
               aria-describedby="imageHelp imageClientError">
        <%-- "true" when the seller removed the saved image (edit page). --%>
        <input type="hidden" id="removeImage" name="removeImage" value="${productForm.removeImage}">

        <!-- Preview: the saved image, or the newly chosen file -->
        <div id="imagePreview" class="${showCurrent ? 'flex' : 'hidden'} items-center gap-4 rounded-xl border border-hk-strong bg-hk-soft p-3">
          <img id="imagePreviewImg" src="<c:if test='${showCurrent}'><c:out value='${currentImageUrl}'/></c:if>" alt="معاينة صورة المنتج"
               onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'"
               class="h-24 w-24 shrink-0 rounded-lg bg-white object-cover">
          <div class="flex min-w-0 flex-1 flex-col gap-2">
            <span id="imageFileName" class="truncate text-sm text-hk-muted" dir="auto">الصورة الحالية</span>
            <div class="flex flex-wrap gap-2">
              <button type="button" id="imageChange" class="min-h-[42px] rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft">تغيير الصورة</button>
              <button type="button" id="imageRemove" class="min-h-[42px] rounded-full border border-hk-danger/50 bg-white px-4 text-sm font-semibold text-hk-danger transition hover:bg-hk-pink">إزالة الصورة</button>
            </div>
          </div>
        </div>

        <!-- Choose box (shown when there is no image yet) -->
        <label id="imagePicker" for="imageFile"
               class="${showCurrent ? 'hidden' : 'flex'} cursor-pointer flex-col items-center justify-center gap-2 rounded-xl border-2 border-dashed ${imageHasError ? 'border-hk-danger bg-hk-pink' : 'border-hk-strong bg-hk-soft'} px-4 py-8 text-center transition hover:border-hk-mint peer-focus-visible:border-hk-green2 peer-focus-visible:ring-4 peer-focus-visible:ring-hk-pale">
          <svg class="h-10 w-10 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="9" cy="10" r="2"/><path d="m21 16-5-5-9 9"/>
          </svg>
          <span class="font-semibold text-hk-green">اختر صورة من جهازك</span>
          <span id="imageHelp" class="text-sm text-hk-muted">JPG أو PNG أو WEBP، بحجم أقصاه 5 ميغابايت. بدون صورة تظهر أيقونة بدلاً منها.</span>
        </label>

        <p id="imageClientError" class="hidden text-sm text-hk-danger" aria-live="polite"></p>
        <c:if test="${chooseImageAgain and not imageHasError}">
          <p class="text-sm text-hk-amber">لم يُحفظ المنتج بسبب الأخطاء أعلاه، لذلك يرجى اختيار الصورة مرة أخرى.</p>
        </c:if>
        <form:errors path="imageFile" cssClass="text-sm text-hk-danger" />
      </div>

      <label class="flex cursor-pointer items-center gap-3 rounded-xl bg-hk-soft px-4 py-3.5">
        <form:checkbox path="availability" cssClass="h-5 w-5 accent-hk-green" />
        <span class="flex flex-col">
          <span class="font-semibold">متاح للبيع</span>
          <span class="text-sm text-hk-muted">عند إيقافه يختفي المنتج من المتجر دون حذفه.</span>
        </span>
      </label>

      <div class="flex flex-wrap gap-3">
        <button type="submit" class="min-h-[52px] rounded-full bg-hk-green px-7 text-base font-semibold text-white transition hover:bg-hk-ink">${isNew ? 'نشر المنتج' : 'حفظ التعديلات'}</button>
        <a href="${ctx}/seller/products" class="grid min-h-[52px] place-items-center rounded-full border border-hk-green bg-white px-5 text-[15px] font-semibold text-hk-green transition hover:bg-hk-soft">إلغاء</a>
      </div>
    </form:form>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>