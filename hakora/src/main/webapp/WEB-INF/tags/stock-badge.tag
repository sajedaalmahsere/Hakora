<%@ tag pageEncoding="UTF-8" body-content="empty" description="Product visibility / stock badge (seller dashboard)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Usage: <hk:stock-badge product="${p}" />   (uses Product.getStockStatus(): hidden | out | low | ok) --%>
<%@ attribute name="product" required="true" type="com.axsos.hakora.model.Product" %>
<c:set var="s" value="${product.stockStatus}" />
<span class="inline-flex items-center whitespace-nowrap rounded-md px-2.5 text-[13px] font-semibold leading-6
             ${s == 'hidden' ? 'bg-gray-100 text-gray-700' : s == 'out' ? 'bg-red-100 text-red-800' : s == 'low' ? 'bg-amber-100 text-amber-900' : 'bg-brand-200 text-brand-900'}">
  <c:choose>
    <c:when test="${s == 'hidden'}">مخفي</c:when>
    <c:when test="${s == 'out'}">نفدت الكمية</c:when>
    <c:when test="${s == 'low'}">كمية قليلة</c:when>
    <c:otherwise>نشط</c:otherwise>
  </c:choose>
</span>