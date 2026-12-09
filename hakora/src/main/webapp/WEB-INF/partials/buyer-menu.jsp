<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Buyer dashboard side menu (desktop) / scrollable tab bar (tablet & mobile).
  Needs:  ${buyer}     – the signed-in User
          ${buyerTab}  – overview | orders | addresses | profile
--%>
<c:set var="menuOn" value="bg-brand-700 text-white" />
<c:set var="menuOff" value="text-brand-900 hover:bg-brand-50" />
<aside class="w-full shrink-0 lg:w-64" aria-label="لوحة تحكم المشتري">
  <div class="rounded-2xl border border-brand-100 bg-white p-2 lg:p-3">
    <div class="mb-2 hidden items-center gap-3 border-b border-brand-100 px-2 pb-3 pt-1 lg:flex">
      <span class="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-brand-100 font-bold text-brand-800" aria-hidden="true"><c:out value="${fn:substring(buyer.fullName, 0, 1)}" /></span>
      <span class="flex min-w-0 flex-col leading-snug">
        <strong class="truncate"><c:out value="${buyer.fullName}" /></strong>
        <span class="text-[13px] text-brand-600/80">حساب مشترٍ</span>
      </span>
    </div>
    <nav class="flex gap-1.5 overflow-x-auto lg:flex-col lg:gap-1" aria-label="أقسام لوحة التحكم">
      <%-- tab:url:label --%>
      <c:forTokens var="entry" delims="," items="overview:dashboard:نظرة عامة,orders:orders:طلباتي,addresses:addresses:عناويني,profile:profile:حسابي">
        <c:set var="parts" value="${fn:split(entry, ':')}" />
        <a href="${ctx}/buyer/${parts[1]}" ${buyerTab == parts[0] ? 'aria-current="page"' : ''}
           class="flex h-11 shrink-0 items-center whitespace-nowrap rounded-xl px-4 text-[15px] font-semibold transition ${buyerTab == parts[0] ? menuOn : menuOff}">${parts[2]}</a>
      </c:forTokens>
    </nav>
    <div class="mt-2 hidden border-t border-brand-100 pt-2 lg:block">
      <a href="${ctx}/logout" class="flex h-11 items-center rounded-xl px-4 text-[15px] font-semibold text-red-700 transition hover:bg-red-50">تسجيل الخروج</a>
    </div>
  </div>
</aside>
