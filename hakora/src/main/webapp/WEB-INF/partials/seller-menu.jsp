<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Seller dashboard side menu (desktop) / scrollable tab bar (tablet & mobile).
  Needs:  ${seller}         – the signed-in User (with sellerProfile)
          ${sellerTab}      – overview | products | new | orders | store | profile
          ${newOrderCount}  – number on the «الطلبات» badge (SellerController adds it to every page)
--%>
<c:set var="menuOn" value="bg-brand-700 text-white" />
<c:set var="menuOff" value="text-brand-900 hover:bg-brand-50" />
<aside class="w-full shrink-0 lg:w-64" aria-label="لوحة تحكم البائع">
  <div class="rounded-2xl border border-brand-100 bg-white p-2 lg:p-3">
    <div class="mb-2 hidden items-center gap-3 border-b border-brand-100 px-2 pb-3 pt-1 lg:flex">
      <span class="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-brand-100 font-bold text-brand-800" aria-hidden="true"><c:out value="${fn:substring(seller.sellerProfile.businessName, 0, 1)}" /></span>
      <span class="flex min-w-0 flex-col leading-snug">
        <strong class="truncate"><c:out value="${seller.sellerProfile.businessName}" /></strong>
        <span class="truncate text-[13px] text-brand-600/80">
          <c:choose><c:when test="${seller.sellerProfile.sellerType == 'FARMER'}">مزارع</c:when><c:otherwise>منتج منزلي</c:otherwise></c:choose><c:if test="${not empty seller.sellerProfile.city}"> · <c:out value="${seller.sellerProfile.city}" /></c:if>
        </span>
      </span>
    </div>
    <nav class="flex gap-1.5 overflow-x-auto lg:flex-col lg:gap-1" aria-label="أقسام لوحة البائع">
      <%-- tab:url:label --%>
      <c:forTokens var="entry" delims="," items="overview:dashboard:نظرة عامة,products:products:منتجاتي,new:products/new:إضافة منتج,orders:orders:الطلبات,store:store:ملف المتجر,profile:profile:ملفي الشخصي">
        <c:set var="parts" value="${fn:split(entry, ':')}" />
        <a href="${ctx}/seller/${parts[1]}" ${sellerTab == parts[0] ? 'aria-current="page"' : ''}
           class="flex h-11 shrink-0 items-center gap-2 whitespace-nowrap rounded-xl px-4 text-[15px] font-semibold transition ${sellerTab == parts[0] ? menuOn : menuOff}">
          ${parts[2]}
          <c:if test="${parts[0] == 'orders' and newOrderCount > 0}">
            <span class="min-w-5 rounded-full bg-amber-300 px-1.5 text-center text-xs font-bold leading-5 text-brand-900">${newOrderCount}</span>
          </c:if>
        </a>
      </c:forTokens>
    </nav>
    <div class="mt-2 hidden border-t border-brand-100 pt-2 lg:block">
      <form action="${ctx}/logout" method="post">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
        <button type="submit" class="w-full flex h-11 items-center rounded-xl px-4 text-[15px] font-semibold text-red-700 transition hover:bg-red-50">تسجيل الخروج</button>
      </form>
    </div>
  </div>
</aside>