<%@ tag pageEncoding="UTF-8" body-content="empty" description="Product visibility / stock badge (seller dashboard)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Usage: <hk:stock-badge product="${p}" />   (uses Product.getStockStatus(): hidden | out | low | ok)
     Says it in words: low -> «باقي 3 فقط», out -> «نفد» (keys stock.* in i18n.js). --%>
<%@ attribute name="product" required="true" type="com.axsos.hakora.model.Product" %>
<c:set var="s" value="${product.stockStatus}" />
<span class="hk-chip ${s == 'hidden' ? 'bg-hk-divider text-hk-muted' : s == 'out' ? 'bg-hk-pink text-hk-danger' : s == 'low' ? 'bg-hk-honey text-hk-ink' : 'bg-hk-pale text-hk-ink'}">
  <c:choose>
    <c:when test="${s == 'hidden'}">مخفي</c:when>
    <c:when test="${s == 'out'}"><span data-i18n="stock.out"></span></c:when>
    <c:when test="${s == 'low'}"><span data-i18n="stock.leftPre"></span> <bdi>${product.quantity}</bdi> <span data-i18n="stock.leftPost"></span></c:when>
    <c:otherwise>نشط</c:otherwise>
  </c:choose>
</span>
