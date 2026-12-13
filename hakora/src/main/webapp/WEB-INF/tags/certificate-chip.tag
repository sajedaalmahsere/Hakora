<%@ tag pageEncoding="UTF-8" body-content="empty" description="Health certificate status chip (store page and admin pages)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Usage: <hk:certificate-chip status="${status}" />            -> «سارية» / «تنتهي قريباً» / «منتهية» / «لم تُرفع»
         <hk:certificate-chip status="${status}" compact="true" /> -> «شهادة صحية» in the status colour, or «بدون شهادة» (admin list)

  status = CertificateService.statusOf(...): NONE, VALID, SOON or EXPIRED. The server decides it, this tag only shows it.
  Colours: VALID pale green, SOON honey, EXPIRED light red, NONE grey.
--%>
<%@ attribute name="status" required="true" %>
<%@ attribute name="compact" required="false" type="java.lang.Boolean" %>
<c:choose>
  <c:when test="${status == 'VALID'}"><c:set var="chipCls" value="bg-hk-pale text-hk-green" /></c:when>
  <c:when test="${status == 'SOON'}"><c:set var="chipCls" value="bg-hk-honey/40 text-hk-amber" /></c:when>
  <c:when test="${status == 'EXPIRED'}"><c:set var="chipCls" value="bg-hk-pink text-hk-danger" /></c:when>
  <c:otherwise><c:set var="chipCls" value="bg-hk-soft text-hk-muted" /></c:otherwise>
</c:choose>
<%-- The status word (also read by screen readers in the short chip) --%>
<c:choose>
  <c:when test="${status == 'VALID'}"><c:set var="statusKey" value="seller.cert.status.valid" /><c:set var="statusText" value="سارية" /></c:when>
  <c:when test="${status == 'SOON'}"><c:set var="statusKey" value="seller.cert.status.soon" /><c:set var="statusText" value="تنتهي قريباً" /></c:when>
  <c:when test="${status == 'EXPIRED'}"><c:set var="statusKey" value="seller.cert.status.expired" /><c:set var="statusText" value="منتهية" /></c:when>
  <c:otherwise><c:set var="statusKey" value="admin.cert.notUploaded" /><c:set var="statusText" value="لم تُرفع" /></c:otherwise>
</c:choose>
<c:choose>
  <c:when test="${compact and status == 'NONE'}">
    <span class="hk-chip bg-hk-soft text-hk-muted" data-i18n="admin.cert.without">بدون شهادة</span>
  </c:when>
  <c:when test="${compact}">
    <span class="hk-chip ${chipCls}"><span data-i18n="admin.cert.chip">شهادة صحية</span><span class="sr-only">: <span data-i18n="${statusKey}">${statusText}</span></span></span>
  </c:when>
  <c:otherwise>
    <span class="hk-chip ${chipCls} font-semibold" data-i18n="${statusKey}">${statusText}</span>
  </c:otherwise>
</c:choose>
