<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Buyer dashboard menu – used by every /buyer/** page (also «مشترياتي» / «عناويني» for a seller).
    Desktop (lg and up): sticky white card on the start side (right in RTL):
                         the user (avatar + name), the items in one column, then «تسجيل الخروج».
    Mobile / tablet:     the same items as a horizontal bar under the header that scrolls sideways.

  Needs:  ${buyerTab}            – overview | orders | addresses | profile  (the active item)
          sessionScope.userName  – the name shown at the top (same value as the header's account button)

  Every item is the same pill row: 48px high, icon + text, aligned to the start.
  Active item: green background, white text, aria-current="page".
  «تسجيل الخروج» is a POST form with CSRF (logging out changes data, so it is not a plain link).
  TODO (needs an ERD change that is not approved yet): notifications page / bell – not in the menu.
--%>
<%-- A seller who buys from other sellers sees only «مشترياتي» and «عناويني»: the buyer overview and
     profile are buyer-only (SecurityConfig), a seller has their own dashboard and store profile. --%>
<c:set var="menuIsSeller" value="${pageContext.request.isUserInRole('SELLER')}" />
<c:set var="menuItems" value="${menuIsSeller
    ? 'orders:orders:مشترياتي,addresses:addresses:عناويني'
    : 'overview:dashboard:نظرة عامة,orders:orders:طلباتي,addresses:addresses:عناويني,profile:profile:ملفي الشخصي'}" />
<c:set var="menuRow" value="flex h-12 items-center gap-3 whitespace-nowrap rounded-full px-4 text-start text-base font-semibold transition lg:w-full" />
<c:set var="menuOn" value="bg-hk-green text-white" />
<c:set var="menuOff" value="bg-transparent text-hk-text hover:bg-hk-soft" />
<aside id="buyerMenu" class="w-full shrink-0 lg:sticky lg:top-[88px] lg:w-64" aria-labelledby="buyerMenuTitle">
  <div class="rounded-[24px] bg-white p-3 shadow-card">
    <h2 id="buyerMenuTitle" class="sr-only">${menuIsSeller ? 'مشترياتي' : 'لوحة المشتري'}</h2>

    <%-- The user (desktop only), like the old seller menu: avatar (first letter) + name, divider under it --%>
    <div class="mb-2 hidden items-center gap-3 border-b border-hk-divider px-1 pb-3 lg:flex">
      <span class="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-hk-pale font-semibold text-hk-ink" aria-hidden="true"><c:out value="${fn:substring(sessionScope.userName, 0, 1)}" /></span>
      <strong class="min-w-0 truncate text-base text-hk-ink" dir="auto"><c:out value="${sessionScope.userName}" /></strong>
    </div>

    <ul class="flex gap-1 overflow-x-auto lg:flex-col lg:overflow-visible">
      <%-- tab:url:label --%>
      <c:forTokens var="entry" delims="," items="${menuItems}">
        <c:set var="parts" value="${fn:split(entry, ':')}" />
        <li class="shrink-0">
          <a href="${ctx}/buyer/${parts[1]}" ${buyerTab == parts[0] ? 'aria-current="page"' : ''}
             class="${menuRow} ${buyerTab == parts[0] ? menuOn : menuOff}">
            <svg class="h-5 w-5 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
              <c:choose>
                <%-- bag (same as the header cart) --%>
                <c:when test="${parts[0] == 'orders'}"><path d="M5 8h14l-1 12H6z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/></c:when>
                <%-- map pin --%>
                <c:when test="${parts[0] == 'addresses'}"><path d="M12 21s-7-6.2-7-11a7 7 0 0 1 14 0c0 4.8-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/></c:when>
                <%-- person --%>
                <c:when test="${parts[0] == 'profile'}"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.6-6 8-6s8 2 8 6"/></c:when>
                <%-- four squares (overview) --%>
                <c:otherwise><rect x="4" y="4" width="7" height="7" rx="1.5"/><rect x="13" y="4" width="7" height="7" rx="1.5"/><rect x="4" y="13" width="7" height="7" rx="1.5"/><rect x="13" y="13" width="7" height="7" rx="1.5"/></c:otherwise>
              </c:choose>
            </svg>
            <span>${parts[2]}</span>
          </a>
        </li>
      </c:forTokens>

      <%-- Logout: after a light divider (desktop), same row size, red text, no background --%>
      <li class="shrink-0 lg:mt-1 lg:border-t lg:border-hk-divider lg:pt-2">
        <form action="${ctx}/logout" method="post">
          <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
          <button type="submit" class="${menuRow} w-full bg-transparent text-hk-danger hover:bg-[#F9E1DD]">
            <svg class="h-5 w-5 shrink-0 rtl:-scale-x-100" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14 4h4a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2h-4"/><path d="M10 16l-4-4 4-4"/><path d="M6 12h10"/></svg>
            <span>تسجيل الخروج</span>
          </button>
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
