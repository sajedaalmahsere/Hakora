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

      <%-- Health certificate: only for «منتج منزلي». js/seller-certificate.js shows / hides the box when the type changes,
           and handles choose / change / remove. Only the seller and the admin can open the file (never buyers).
           Model (SellerController.showStoreForm): certificateType, certificateStatus, certificateExpiry,
           certificateUploadedAt (only when a certificate is saved), chooseCertificateAgain (after an error). --%>
      <c:set var="storeBinding" value="${requestScope['org.springframework.validation.BindingResult.storeForm']}" />
      <c:set var="certHasError" value="${storeBinding != null and storeBinding.hasFieldErrors('certificateFile')}" />
      <c:set var="hasSavedCert" value="${not empty certificateStatus}" />
      <c:set var="certBtn" value="min-h-[42px] rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft" />
      <c:set var="certRemoveBtn" value="min-h-[42px] rounded-full border border-hk-danger/50 bg-white px-4 text-sm font-semibold text-hk-danger transition hover:bg-hk-pink" />
      <section id="certBox" aria-labelledby="certTitle"
               class="${storeForm.sellerType == 'HOME_PRODUCER' ? 'flex' : 'hidden'} flex-col gap-4 rounded-2xl border border-hk-divider bg-hk-page p-4 sm:p-5">
        <div class="flex flex-col gap-1">
          <h2 id="certTitle" class="flex flex-wrap items-baseline gap-x-2 text-base font-bold text-hk-ink">
            <span data-i18n="seller.cert.title">الشهادة الصحية</span>
            <span class="text-sm font-normal text-hk-muted" data-i18n="seller.cert.optional">(اختياري)</span>
          </h2>
          <p class="text-sm leading-relaxed text-hk-muted" data-i18n="seller.cert.note">ارفع شهادة صحية سارية (من وزارة الصحة أو البلدية). تظهر للمدير فقط ولا تظهر للمشترين.</p>
        </div>

        <%-- The real file input is hidden; the dashed box below opens it. --%>
        <input type="file" id="certificateFile" name="certificateFile" class="hidden" tabindex="-1" aria-hidden="true"
               accept="application/pdf,image/jpeg,image/png,image/webp">
        <%-- "true" when the seller pressed «إزالة الملف» on the saved certificate --%>
        <input type="hidden" id="removeCertificate" name="removeCertificate" value="${storeForm.removeCertificate}">

        <div class="flex flex-col gap-2">
          <span class="text-sm font-semibold" data-i18n="seller.cert.file">ملف الشهادة</span>

          <%-- 1. The saved certificate --%>
          <c:if test="${hasSavedCert}">
            <div id="certSaved" class="${storeForm.removeCertificate ? 'hidden' : 'flex'} flex-col gap-3 rounded-xl border border-hk-strong bg-white p-3.5">
              <div class="flex flex-wrap items-center gap-2">
                <svg class="h-5 w-5 shrink-0 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5"/><path d="M9 14l2 2 4-4"/></svg>
                <%-- «ملف PDF» / «صورة JPG» (we show the type, not the file name: the saved name is random) --%>
                <c:choose>
                  <c:when test="${certificateType == 'PDF'}"><strong class="text-sm" data-i18n="seller.cert.type.PDF">ملف PDF</strong></c:when>
                  <c:when test="${certificateType == 'PNG'}"><strong class="text-sm" data-i18n="seller.cert.type.PNG">صورة PNG</strong></c:when>
                  <c:when test="${certificateType == 'WEBP'}"><strong class="text-sm" data-i18n="seller.cert.type.WEBP">صورة WEBP</strong></c:when>
                  <c:otherwise><strong class="text-sm" data-i18n="seller.cert.type.JPG">صورة JPG</strong></c:otherwise>
                </c:choose>
                <hk:certificate-chip status="${certificateStatus}" />
              </div>
              <dl class="grid grid-cols-[auto_minmax(0,1fr)] gap-x-4 gap-y-1.5 text-sm">
                <dt class="text-hk-muted" data-i18n="seller.cert.uploadedAt">تاريخ الرفع</dt>
                <dd><bdi dir="ltr"><c:out value="${certificateUploadedAt}" /></bdi></dd>
                <dt class="text-hk-muted" data-i18n="seller.cert.expiresOn">تاريخ الانتهاء</dt>
                <dd>
                  <c:choose>
                    <c:when test="${empty certificateExpiry}"><span data-i18n="seller.cert.noDate">غير محدد</span></c:when>
                    <c:otherwise><bdi dir="ltr"><c:out value="${certificateExpiry}" /></bdi></c:otherwise>
                  </c:choose>
                </dd>
              </dl>
              <c:if test="${certificateStatus == 'EXPIRED'}">
                <p class="text-sm font-semibold text-hk-danger" data-i18n="seller.cert.expiredNote">يرجى رفع شهادة جديدة.</p>
              </c:if>
              <div class="flex flex-wrap gap-2">
                <%-- The file opens only for a saved «منتج منزلي» store (a farmer's certificate is hidden) --%>
                <c:if test="${seller.sellerProfile.sellerType == 'HOME_PRODUCER'}">
                  <a href="${ctx}/seller/store/certificate" target="_blank" rel="noopener"
                     class="inline-flex min-h-[42px] items-center rounded-full bg-hk-green px-4 text-sm font-semibold text-white transition hover:bg-hk-ink"
                     data-i18n="seller.cert.view">عرض الشهادة</a>
                </c:if>
                <button type="button" id="certChange" class="${certBtn}" data-i18n="seller.cert.change">تغيير الملف</button>
                <button type="button" id="certRemove" class="${certRemoveBtn}" data-i18n="seller.cert.remove">إزالة الملف</button>
              </div>
            </div>

            <%-- After «إزالة الملف»: the file is deleted only when the form is saved --%>
            <div id="certRemoved" class="${storeForm.removeCertificate ? 'flex' : 'hidden'} flex-wrap items-center justify-between gap-2 rounded-xl border border-hk-danger/40 bg-hk-pink px-3.5 py-3 text-sm">
              <span data-i18n="seller.cert.removedNote">ستُحذف الشهادة عند حفظ التغييرات.</span>
              <button type="button" id="certUndo" class="min-h-[36px] font-semibold text-hk-green underline underline-offset-4" data-i18n="seller.cert.undo">تراجع</button>
            </div>
          </c:if>

          <%-- 2. The newly chosen file (not uploaded yet) --%>
          <div id="certChosen" class="hidden items-start gap-3 rounded-xl border border-hk-strong bg-white p-3.5">
            <svg class="mt-0.5 h-5 w-5 shrink-0 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5"/></svg>
            <div class="flex min-w-0 flex-1 flex-col gap-2">
              <span id="certChosenName" class="truncate text-sm font-semibold text-hk-ink" dir="auto" data-no-tr></span>
              <c:if test="${hasSavedCert}">
                <span class="text-xs text-hk-muted" data-i18n="seller.cert.replaceNote">سيحل محل الشهادة الحالية عند الحفظ.</span>
              </c:if>
              <div class="flex flex-wrap gap-2">
                <button type="button" id="certChosenChange" class="${certBtn}" data-i18n="seller.cert.change">تغيير الملف</button>
                <button type="button" id="certChosenRemove" class="${certRemoveBtn}" data-i18n="seller.cert.remove">إزالة الملف</button>
              </div>
            </div>
          </div>

          <%-- 3. The dashed choose box (no certificate yet, or the saved one was removed) --%>
          <button type="button" id="certPicker" aria-describedby="certHelp"
                  class="${hasSavedCert and not storeForm.removeCertificate ? 'hidden' : 'flex'} w-full cursor-pointer flex-col items-center justify-center gap-1.5 rounded-xl border-2 border-dashed ${certHasError ? 'border-hk-danger bg-hk-pink' : 'border-hk-mint bg-white'} px-4 py-7 text-center transition hover:border-hk-green2 focus-visible:border-hk-green2 focus-visible:outline-none focus-visible:ring-4 focus-visible:ring-hk-pale">
            <svg class="h-9 w-9 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 16V4"/><path d="M7 9l5-5 5 5"/><path d="M5 16v3a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-3"/></svg>
            <span class="font-semibold text-hk-green" data-i18n="seller.cert.choose">اختر ملف الشهادة</span>
            <span id="certHelp" class="text-sm text-hk-muted" data-i18n="seller.cert.help">PDF أو JPG أو PNG أو WEBP · حتى 5 ميغابايت</span>
          </button>

          <%-- Quick checks in the browser (the server checks the real file again) --%>
          <p id="certErrType" class="hidden text-sm text-hk-danger" aria-live="polite" data-i18n="seller.cert.errType">نوع الملف غير مدعوم. اختر ملف PDF أو صورة JPG أو PNG أو WEBP.</p>
          <p id="certErrSize" class="hidden text-sm text-hk-danger" aria-live="polite" data-i18n="seller.cert.errSize">حجم الملف كبير جداً. الحد الأقصى 5 ميغابايت.</p>
          <c:if test="${chooseCertificateAgain and not certHasError}">
            <p class="text-sm text-hk-amber" data-i18n="seller.cert.chooseAgain">لم يُحفظ الملف بسبب الأخطاء أعلاه، لذلك يرجى اختيار الملف مرة أخرى.</p>
          </c:if>
          <form:errors path="certificateFile" cssClass="text-sm text-hk-danger" />
        </div>

        <div class="flex flex-col gap-2 sm:max-w-xs">
          <form:label path="certificateExpiry" cssClass="text-sm font-semibold"><span data-i18n="seller.cert.expiry">تاريخ انتهاء الشهادة</span> <span class="font-normal text-hk-muted" data-i18n="seller.cert.optional">(اختياري)</span></form:label>
          <form:input path="certificateExpiry" type="date" dir="ltr" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
          <form:errors path="certificateExpiry" cssClass="text-sm text-hk-danger" />
        </div>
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