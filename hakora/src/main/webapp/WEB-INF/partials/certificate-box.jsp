<%@ page pageEncoding="UTF-8" %>
<%--
  Health certificate fields: included in seller-store.jsp and seller-product-form.jsp, INSIDE the <form:form>
  (both forms have the fields certificateFile and certificateExpiry). The certificate is REQUIRED for home producers.

  The page sets before the include: ctx, seller, fieldCls, errorCls, certBinding (the form's BindingResult).
  From SellerController.addCertificateInfo (only when a certificate is saved): certificateType, certificateStatus,
  savedCertificateExpiry, certificateUploadedAt, certificateUsable (has a date and is not expired).
  chooseCertificateAgain = a file was chosen but the form had errors (browsers can't keep it).
  js/seller-certificate.js: choose / change / remove the new file.
--%>
<c:set var="certFileError" value="${certBinding != null and certBinding.hasFieldErrors('certificateFile')}" />
<c:set var="certDateError" value="${certBinding != null and certBinding.hasFieldErrors('certificateExpiry')}" />
<c:set var="hasSavedCert" value="${not empty certificateStatus}" />
<%-- open = show the upload part (file + date): no usable certificate, or there was an error / a file to choose again --%>
<c:set var="certOpen" value="${not certificateUsable or certFileError or certDateError or chooseCertificateAgain}" />
<c:set var="certBtn" value="min-h-[42px] rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft" />
<c:set var="certRemoveBtn" value="min-h-[42px] rounded-full border border-hk-danger/50 bg-white px-4 text-sm font-semibold text-hk-danger transition hover:bg-hk-pink" />

<div id="certFields" data-open="${certOpen}" class="flex flex-col gap-4">
  <%-- The real file input is hidden; the dashed box below opens it. --%>
  <input type="file" id="certificateFile" name="certificateFile" class="hidden" tabindex="-1" aria-hidden="true"
         accept="application/pdf,image/jpeg,image/png,image/webp">

  <div class="flex flex-col gap-2">
    <span class="text-sm font-semibold" data-i18n="seller.cert.file">ملف الشهادة</span>

    <%-- 1. The saved certificate --%>
    <c:if test="${hasSavedCert}">
      <div id="certSaved" class="flex flex-col gap-3 rounded-xl border border-hk-strong bg-white p-3.5">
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
              <c:when test="${empty savedCertificateExpiry}"><span data-i18n="seller.cert.noDate">غير محدد</span></c:when>
              <c:otherwise><bdi dir="ltr"><c:out value="${savedCertificateExpiry}" /></bdi></c:otherwise>
            </c:choose>
          </dd>
        </dl>
        <c:if test="${not certificateUsable}">
          <p class="text-sm font-semibold text-hk-danger" data-i18n="seller.cert.expiredNote">يرجى رفع شهادة جديدة.</p>
        </c:if>
        <div class="flex flex-wrap gap-2">
          <%-- The file opens only for a saved «منتج منزلي» store (a farmer's certificate is hidden) --%>
          <c:if test="${seller.sellerProfile.sellerType == 'HOME_PRODUCER'}">
            <a href="${ctx}/seller/store/certificate" target="_blank" rel="noopener"
               class="inline-flex min-h-[42px] items-center rounded-full bg-hk-green px-4 text-sm font-semibold text-white transition hover:bg-hk-ink"
               data-i18n="seller.cert.view">عرض الشهادة</a>
          </c:if>
          <c:if test="${certificateUsable}">
            <button type="button" id="certChange" class="${certBtn}" data-i18n="seller.cert.change">تغيير الملف</button>
          </c:if>
        </div>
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

    <%-- 3. The dashed choose box (no usable certificate yet) --%>
    <button type="button" id="certPicker" aria-describedby="certHelp"
            class="${certOpen ? 'flex' : 'hidden'} w-full cursor-pointer flex-col items-center justify-center gap-1.5 rounded-xl border-2 border-dashed ${certFileError ? 'border-hk-danger bg-hk-pink' : 'border-hk-mint bg-white'} px-4 py-7 text-center transition hover:border-hk-green2 focus-visible:border-hk-green2 focus-visible:outline-none focus-visible:ring-4 focus-visible:ring-hk-pale">
      <svg class="h-9 w-9 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 16V4"/><path d="M7 9l5-5 5 5"/><path d="M5 16v3a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-3"/></svg>
      <span class="font-semibold text-hk-green" data-i18n="seller.cert.choose">اختر ملف الشهادة</span>
      <span id="certHelp" class="text-sm text-hk-muted" data-i18n="seller.cert.help">PDF أو JPG أو PNG أو WEBP · حتى 5 ميغابايت</span>
    </button>

    <%-- Quick checks in the browser (the server checks the real file again) --%>
    <p id="certErrType" class="hidden text-sm text-hk-danger" aria-live="polite" data-i18n="seller.cert.errType">نوع الملف غير مدعوم. اختر ملف PDF أو صورة JPG أو PNG أو WEBP.</p>
    <p id="certErrSize" class="hidden text-sm text-hk-danger" aria-live="polite" data-i18n="seller.cert.errSize">حجم الملف كبير جداً. الحد الأقصى 5 ميغابايت.</p>
    <c:if test="${chooseCertificateAgain and not certFileError}">
      <p class="text-sm text-hk-amber" data-i18n="seller.cert.chooseAgain">لم يُحفظ الملف بسبب الأخطاء أعلاه، لذلك يرجى اختيار الملف مرة أخرى.</p>
    </c:if>
    <form:errors path="certificateFile" cssClass="text-sm text-hk-danger" />
  </div>

  <%-- The expiry date of the NEW file (required with it). Shown together with the upload part. --%>
  <div id="certDate" class="${certOpen ? 'flex' : 'hidden'} flex-col gap-2 sm:max-w-xs">
    <form:label path="certificateExpiry" cssClass="text-sm font-semibold" data-i18n="seller.cert.expiry">تاريخ انتهاء الشهادة</form:label>
    <form:input path="certificateExpiry" type="date" dir="ltr" cssClass="${fieldCls} text-start" cssErrorClass="${errorCls} text-start" />
    <form:errors path="certificateExpiry" cssClass="text-sm text-hk-danger" />
  </div>
</div>
