<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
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
  <script src="${ctx}/js/product-camera.js" defer></script>
  <script src="${ctx}/js/seller-certificate.js" defer></script>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<%-- Full width (no side menu): the seller links are in the header nav, profile + logout in the account menu.
     The back link, title, messages and the form share ONE centred column (max-w-3xl), so they line up. --%>
<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:px-10 lg:pt-10">

  <main class="mx-auto flex w-full min-w-0 max-w-3xl flex-col gap-6">
    <header class="flex flex-col gap-3">
      <%-- The arrow points right in Arabic (= back) and is turned around in English --%>
      <a href="${ctx}/seller/products" class="inline-flex min-h-[32px] items-center gap-1.5 self-start rounded-full text-sm font-semibold text-hk-green transition hover:text-hk-ink hover:underline">
        <svg class="h-4 w-4 rtl:rotate-0 ltr:rotate-180" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
        <span data-i18n="product.form.back">منتجاتي</span>
      </a>
      <div>
        <h1 class="heading text-3xl font-semibold leading-tight text-hk-green">${isNew ? 'إضافة منتج جديد' : 'تعديل المنتج'}</h1>
        <p class="mt-1.5 text-hk-muted">الحقول المعلّمة بـ <span class="text-hk-danger">*</span> مطلوبة.</p>
      </div>
    </header>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <%-- enctype="multipart/form-data" is required: without it the browser sends only the file NAME, not the file.
         The card has 4 groups (sections) with a thin line between them: 20px between fields, 28-32px between groups. --%>
    <form:form modelAttribute="productForm" action="${ctx}/seller/products${isNew ? '' : '/'.concat(productId)}" method="post" enctype="multipart/form-data" novalidate="novalidate"
               cssClass="flex w-full flex-col rounded-[24px] bg-white shadow-card p-5 sm:p-8">

      <!-- 1. Product details -->
      <section class="flex flex-col gap-5" aria-labelledby="groupInfo">
        <h2 id="groupInfo" class="text-base font-bold text-hk-ink" data-i18n="product.form.group.info">معلومات المنتج</h2>

        <div class="flex flex-col gap-2">
          <form:label path="name" cssClass="text-sm font-bold">اسم المنتج <span class="text-hk-danger">*</span></form:label>
          <form:input path="name" maxlength="100" placeholder="مثال: مكدوس بيتي" cssClass="${fieldCls}" cssErrorClass="${errorCls}" />
          <form:errors path="name" cssClass="text-sm text-hk-danger" />
        </div>

        <div class="flex flex-col gap-2">
          <form:label path="description" cssClass="text-sm font-bold">الوصف <span class="text-hk-danger">*</span></form:label>
          <form:textarea path="description" rows="4" maxlength="1000" placeholder="صف المنتج: المكونات، الحجم أو الوزن، طريقة التحضير…" cssClass="${areaCls}" cssErrorClass="${areaErrorCls}" />
          <form:errors path="description" cssClass="text-sm text-hk-danger" />
        </div>

        <div class="grid gap-5 sm:grid-cols-2">
          <div class="flex flex-col gap-2">
            <form:label path="categoryId" cssClass="text-sm font-bold">الفئة <span class="text-hk-danger">*</span></form:label>
            <form:select path="categoryId" cssClass="${fieldCls}" cssErrorClass="${errorCls}">
              <form:option value="" label="اختر الفئة" />
              <form:options items="${categories}" itemValue="id" itemLabel="name" />
            </form:select>
            <form:errors path="categoryId" cssClass="text-sm text-hk-danger" />
          </div>

          <div class="flex flex-col gap-2">
            <form:label path="unit" cssClass="text-sm font-bold">الوحدة <span class="text-hk-danger">*</span></form:label>
            <form:select path="unit" cssClass="${fieldCls}" cssErrorClass="${errorCls}">
              <form:option value="" label="اختر الوحدة" />
              <form:options items="${units}" />
            </form:select>
            <form:errors path="unit" cssClass="text-sm text-hk-danger" />
          </div>
        </div>
      </section>

      <!-- 2. Price and quantity -->
      <section class="mt-7 flex flex-col gap-5 border-t border-hk-divider pt-7 sm:mt-8 sm:pt-8" aria-labelledby="groupPrice">
        <h2 id="groupPrice" class="text-base font-bold text-hk-ink" data-i18n="product.form.group.price">السعر والكمية</h2>

        <div class="grid gap-5 sm:grid-cols-2">
          <div class="flex flex-col gap-2">
            <form:label path="price" cssClass="text-sm font-bold">السعر (₪) <span class="text-hk-danger">*</span></form:label>
            <form:input path="price" type="number" min="0" step="0.5" inputmode="decimal" dir="ltr" placeholder="0" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
            <form:errors path="price" cssClass="text-sm text-hk-danger" />
          </div>

          <div class="flex flex-col gap-2">
            <form:label path="quantity" cssClass="text-sm font-bold">الكمية المتوفرة <span class="text-hk-danger">*</span></form:label>
            <form:input path="quantity" type="number" min="0" step="1" inputmode="numeric" dir="ltr" placeholder="0" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
            <form:errors path="quantity" cssClass="text-sm text-hk-danger" />
          </div>
        </div>

        <%-- Own row: full width on mobile; on desktop exactly as wide as the price column above (half minus half the 20px gap) --%>
        <div class="flex flex-col gap-2 sm:w-[calc(50%-10px)]">
          <form:label path="productionDate" cssClass="text-sm font-bold">تاريخ الإنتاج أو القطاف <span class="font-normal text-hk-muted">(اختياري)</span></form:label>
          <form:input path="productionDate" type="date" dir="ltr" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
          <form:errors path="productionDate" cssClass="text-sm text-hk-danger" />
        </div>
      </section>

      <!-- 3. Photo (the ids are used by js/product-image.js and the AI photo check – keep them) -->
      <section class="mt-7 flex flex-col gap-5 border-t border-hk-divider pt-7 sm:mt-8 sm:pt-8" aria-labelledby="groupImage">
        <h2 id="groupImage" class="text-base font-bold text-hk-ink" data-i18n="product.form.group.image">الصورة</h2>

        <%-- Product image. showCurrent = there is a saved image and the seller has not removed it. --%>
        <c:set var="showCurrent" value="${not empty currentImageUrl and not productForm.removeImage}" />
        <c:set var="imageHasError" value="${requestScope['org.springframework.validation.BindingResult.productForm'].hasFieldErrors('imageFile')}" />
        <div class="flex flex-col gap-2">
           <span class="text-sm font-semibold">صورة المنتج <span class="font-normal text-brand-600/80"></span></span>

           <%-- The file input stays only to carry the photo to the server. The seller can't open it: the photo comes from the camera. --%>
        <input type="file" id="imageFile" name="imageFile" class="hidden" tabindex="-1" aria-hidden="true"
               accept="image/jpeg,image/png,image/webp">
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
                 <!-- Camera button (shown when there is no image yet) -->
        <button type="button" id="imagePicker" aria-describedby="imageHelp imageClientError"
                class="${showCurrent ? 'hidden' : 'flex'} cursor-pointer flex-col items-center justify-center gap-2 rounded-xl border-2 border-dashed ${imageHasError ? 'border-red-400 bg-red-50' : 'border-brand-200 bg-brand-50'} px-4 py-8 text-center transition hover:border-brand-500/60 focus-visible:border-brand-500 focus-visible:outline-none focus-visible:ring-4 focus-visible:ring-brand-200">
          <svg class="h-10 w-10 text-brand-500" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M4 8h3l2-3h6l2 3h3a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1z"/><circle cx="12" cy="13" r="3.5"/>
          </svg>
          <span class="font-semibold text-brand-700">التقط صورة بالكاميرا</span>
          <span id="imageHelp" class="text-sm text-brand-600/80">صوّر المنتج الآن بكاميرا جهازك. بدون صورة تظهر أيقونة بدلاً منها.</span>
        </button>

        <!-- The live camera: shown while the seller is taking the photo -->
        <div id="cameraBox" class="hidden flex-col gap-3 rounded-xl border border-brand-200 bg-brand-50 p-3">
          <video id="cameraVideo" class="aspect-[4/3] w-full rounded-lg bg-black object-cover" autoplay playsinline muted></video>
          <div class="flex flex-wrap gap-2">
            <button type="button" id="cameraSnap" class="h-11 rounded-xl bg-brand-700 px-5 font-semibold text-white transition hover:bg-brand-800">التقاط الصورة</button>
            <button type="button" id="cameraCancel" class="h-11 rounded-xl border border-brand-700 bg-white px-5 font-semibold text-brand-700 transition hover:bg-brand-50">إلغاء</button>
          </div>
        </div>
        <canvas id="cameraCanvas" class="hidden"></canvas>

          <p id="imageClientError" class="hidden text-sm text-hk-danger" aria-live="polite"></p>
          <c:if test="${chooseImageAgain and not imageHasError}">
           <p class="text-sm text-amber-700">لم يُحفظ المنتج بسبب الأخطاء أعلاه، لذلك يرجى التقاط الصورة مرة أخرى.</p>
          </c:if>
          <form:errors path="imageFile" cssClass="text-sm text-hk-danger" />
        </div>
      </section>

      <%-- Health certificate: REQUIRED for home producers to publish or edit products (one per store, see SellerController.checkCertificate).
           A missing or expired certificate can be uploaded right here; it is saved on the store. --%>
      <c:if test="${certificateRequired}">
        <c:set var="certBinding" value="${requestScope['org.springframework.validation.BindingResult.productForm']}" />
        <section id="certBox" class="mt-7 flex flex-col gap-5 border-t border-hk-divider pt-7 sm:mt-8 sm:pt-8" aria-labelledby="certTitle">
          <div class="flex flex-col gap-1">
            <h2 id="certTitle" class="flex flex-wrap items-baseline gap-x-2 text-base font-bold text-hk-ink">
              <span data-i18n="seller.cert.title">الشهادة الصحية</span>
              <span class="text-sm font-normal text-hk-danger" data-i18n="seller.cert.required">(إجبارية)</span>
            </h2>
            <p class="text-sm leading-relaxed text-hk-muted" data-i18n="seller.cert.productNote">منتجاتك منزلية، لذلك تحتاج شهادة صحية سارية (من وزارة الصحة أو البلدية) لنشر المنتجات أو تعديلها. تظهر للمدير فقط ولا تظهر للمشترين.</p>
          </div>
<%@ include file="/WEB-INF/partials/certificate-box.jsp" %>
        </section>
      </c:if>

      <!-- 4. Publishing -->
      <section class="mt-7 flex flex-col gap-5 border-t border-hk-divider pt-7 sm:mt-8 sm:pt-8" aria-labelledby="groupPublish">
        <h2 id="groupPublish" class="text-base font-bold text-hk-ink" data-i18n="product.form.group.publish">النشر</h2>

        <div class="flex flex-col gap-3">
          <label class="flex cursor-pointer items-center gap-3 rounded-xl bg-hk-soft px-4 py-3.5">
            <form:checkbox path="availability" cssClass="h-5 w-5 accent-hk-green" />
            <span class="flex flex-col">
              <span class="font-semibold">متاح للبيع</span>
              <span class="text-sm text-hk-muted">عند إيقافه يختفي المنتج من المتجر دون حذفه.</span>
            </span>
          </label>

          <%-- New product only. 24 hours = Product.LIFETIME_HOURS; ProductCleanupService deletes or archives it. --%>
          <c:if test="${isNew}">
            <p class="flex items-start gap-2.5 rounded-xl border border-hk-divider bg-hk-page px-4 py-3 text-sm leading-relaxed text-hk-muted">
              <svg class="mt-0.5 h-4 w-4 shrink-0 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>
              <span data-i18n="product.form.lifeNote">بعد النشر يُعرض المنتج 24 ساعة، ثم يُحذف تلقائياً، أو يُؤرشف إذا كان في طلب.</span>
            </p>
          </c:if>
        </div>
      </section>

      <!-- Buttons: one row on desktop; on mobile both full width, the main one first -->
      <div class="mt-7 flex flex-col gap-3 border-t border-hk-divider pt-7 sm:mt-8 sm:flex-row sm:pt-8">
        <button type="submit" class="min-h-[52px] w-full rounded-full bg-hk-green px-7 text-base font-semibold text-white transition hover:bg-hk-ink sm:w-auto">${isNew ? 'نشر المنتج' : 'حفظ التعديلات'}</button>
        <a href="${ctx}/seller/products" class="grid min-h-[52px] w-full place-items-center rounded-full border border-hk-green bg-white px-5 text-[15px] font-semibold text-hk-green transition hover:bg-hk-soft sm:w-auto">إلغاء</a>
      </div>
    </form:form>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
