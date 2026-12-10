<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Buyer dashboard menu «لوحة المشتري» – used by every /buyer/** page.
    Desktop (lg and up): sticky white card on the start side (right in RTL).
    Mobile / tablet:     a horizontal bar under the header that scrolls sideways.

  Needs:  ${buyerTab} – overview | orders | addresses | profile  (the active item)

  Active item: green background, white text, aria-current="page".
  «تسجيل الخروج» is a POST form (logging out changes data, so it is not a plain link).
  TODO (needs an ERD change that is not approved yet): notifications page / bell – not in the menu.
--%>
<c:set var="menuOn" value="bg-[#285943] text-white" />
<c:set var="menuOff" value="text-[#292D27] hover:bg-[#EEF6F1]" />
<aside id="buyerMenu" class="w-full shrink-0 lg:sticky lg:top-[88px] lg:w-64" aria-labelledby="buyerMenuTitle">
  <div class="rounded-2xl border border-[#D5E6DC] bg-white p-2 lg:p-3">
    <h2 id="buyerMenuTitle" class="sr-only px-3 pb-2 pt-1 font-['El_Messiri'] text-lg font-bold text-[#285943] lg:not-sr-only lg:block">لوحة المشتري</h2>

    <ul class="flex gap-1.5 overflow-x-auto lg:flex-col lg:gap-1 lg:overflow-visible">
      <%-- tab:url:label --%>
      <c:forTokens var="entry" delims="," items="overview:dashboard:نظرة عامة,orders:orders:طلباتي,addresses:addresses:عناويني,profile:profile:ملفي الشخصي">
        <c:set var="parts" value="${fn:split(entry, ':')}" />
        <li class="shrink-0">
          <a href="${ctx}/buyer/${parts[1]}" ${buyerTab == parts[0] ? 'aria-current="page"' : ''}
             class="flex h-11 items-center whitespace-nowrap rounded-[10px] px-4 text-[15px] font-semibold transition ${buyerTab == parts[0] ? menuOn : menuOff}">${parts[2]}</a>
        </li>
      </c:forTokens>

      <li class="shrink-0 lg:mt-2 lg:border-t lg:border-[#D5E6DC] lg:pt-2">
        <form action="${ctx}/logout" method="post">
          <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
          <button type="submit" class="flex h-11 w-full items-center whitespace-nowrap rounded-[10px] px-4 text-[15px] font-semibold text-[#A63A2E] transition hover:bg-[#A63A2E]/10">تسجيل الخروج</button>
        </form>
      </li>
    </ul>
  </div>
  <script>
    // Mobile: the menu is a horizontal scroll bar – make sure the active item is visible.
    // ("nearest" does nothing when it is already visible, e.g. on desktop.)
    (function () {
      var active = document.querySelector('#buyerMenu [aria-current="page"]');
      if (active) {
        active.scrollIntoView({ block: 'nearest', inline: 'nearest' });
      }
    })();
  </script>
</aside>
