<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Site navbar (all store pages) – "fresh market" design.
  [logo] [links] … [language] [currency] [cart icon] [account / login + register]
  Below 1080px (Tailwind "nav" screen): logo + cart icon + menu button.
  No search here: the products page has its own search box.

  Set before including:
    ${activeNav}  – which link is highlighted: home | products | vision
                    (sellers: sellerOverview | sellerProducts | sellerOrders | sellerStore | products | purchases)
                    (admin: adminOverview | adminUsers | adminSellers)

  Reads (userName is saved by LoginSuccessHandler after login, for display only):
    pageContext.request.userPrincipal – not null when signed in (Spring Security)
    pageContext.request.isUserInRole('SELLER') – true for seller accounts (sets isSeller)
    pageContext.request.isUserInRole('ADMIN')  – true for the admin account (sets isAdmin): «المدير» chip,
                                                 the 3 admin links, no cart, account menu = «مدير الموقع» + logout
    sessionScope.userName   – shown in the account button
    sessionScope.cartCount  – number on the cart badge (0 if missing); kept up to date by CartService
    jodRate, usdRate, eurRate – today's rates (1 ₪ = ?), only on home / products / product page
                                (ExchangeRateService); null when the API is down -> no currency list

--%>
<c:set var="signedIn" value="${pageContext.request.userPrincipal != null}" />
<c:set var="showCurrency" value="${not empty jodRate and not empty usdRate and not empty eurRate}" scope="request" />
<c:set var="isSeller" value="${pageContext.request.isUserInRole('SELLER')}" />
<c:set var="isAdmin" value="${pageContext.request.isUserInRole('ADMIN')}" />
<c:set var="cartCount" value="${empty sessionScope.cartCount ? 0 : sessionScope.cartCount}" />
<c:set var="navLink" value="whitespace-nowrap border-b-2 py-1.5 transition" />
<c:set var="navOn" value="border-hk-green font-semibold text-hk-green" />
<c:set var="navOff" value="border-transparent font-normal text-hk-text hover:text-hk-green" />
<c:set var="iconBtn" value="grid h-11 w-11 place-items-center rounded-full border border-hk-strong bg-white text-hk-ink transition hover:bg-hk-soft" />
<%-- Nav links as activeNav:path:i18n key. Sellers get their own links; everyone else the store links.
     «الطلبات» (sellerOrders) = orders the seller's STORE received; «مشترياتي» (purchases) = what the seller
     BOUGHT from other sellers (the buyer orders page /buyer/orders). Both roles see the cart.
     Sellers: «السوق» (nav.market) is /products; «مشترياتي» comes last, after a thin divider; «الطلبات» shows
     the new-orders badge when the page has ${newOrderCount} (SellerController adds it to every seller page). --%>
<c:choose>
  <c:when test="${isAdmin}">
    <c:set var="navItems" value="adminOverview:/admin:admin.nav.overview,adminUsers:/admin/users:admin.nav.users,adminSellers:/admin/sellers:admin.nav.sellers,adminProducts:/admin/products:admin.nav.products,adminOrders:/admin/orders:admin.nav.orders" />
  </c:when>
  <c:when test="${isSeller}">
    <c:set var="navItems" value="sellerOverview:/seller/dashboard:nav.sellerOverview,sellerProducts:/seller/products:nav.myProducts,sellerOrders:/seller/orders:nav.sellerOrders,sellerStore:/seller/store:nav.store,products:/products:nav.market,purchases:/buyer/orders:nav.myPurchases" />
  </c:when>
  <c:otherwise>
    <c:set var="navItems" value="home:/:nav.home,products:/products:nav.products,vision:/vision:nav.vision" />
  </c:otherwise>
</c:choose>

<header class="sticky top-0 z-30 border-b border-hk-line bg-[rgba(245,250,246,.9)] backdrop-blur">
  <div class="mx-auto flex max-w-7xl items-center gap-3 px-5 py-3 nav:gap-8 lg:px-10">

    <!-- Logo -->
    <a href="${ctx}${isAdmin ? '/admin' : '/'}" class="flex shrink-0 items-center gap-2.5">
      <span class="grid h-10 w-10 place-items-center rounded-full bg-hk-green text-white">
        <svg class="h-[22px] w-[22px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/>
        </svg>
      </span>
      <%-- Sellers have 6 nav links: between 1080 and 1280px only the round logo is shown, so everything fits --%>
      <span class="text-[22px] font-semibold text-hk-ink ${isSeller ? 'nav:max-xl:sr-only' : ''}" data-i18n="brand.name">حاكورة</span>
      <c:if test="${isAdmin}"><span class="hk-chip bg-hk-ink !min-h-6 !px-2.5 !text-xs text-white" data-i18n="admin.badge">المدير</span></c:if>
    </a>

    <!-- Desktop links (the same list is used by the mobile menu) -->
    <nav class="hidden items-center gap-4 text-[15px] nav:flex xl:gap-6" data-i18n-aria="nav.mainMenu" aria-label="Main menu">
      <c:forTokens var="navItem" delims="," items="${navItems}">
        <c:set var="navParts" value="${fn:split(navItem, ':')}" />
        <c:if test="${navParts[0] == 'purchases'}"><span class="h-5 w-px shrink-0 bg-hk-line" aria-hidden="true"></span></c:if>
        <a href="${ctx}${navParts[1]}" class="${navLink} inline-flex items-center gap-1.5 ${activeNav == navParts[0] ? navOn : navOff}" ${activeNav == navParts[0] ? 'aria-current="page"' : ''}>
          <span data-i18n="${navParts[2]}"></span>
          <c:if test="${navParts[0] == 'sellerOrders' and newOrderCount > 0}"><span class="min-w-5 rounded-full bg-hk-honey px-1.5 text-center text-xs font-semibold leading-5 text-hk-ink">${newOrderCount}</span></c:if>
        </a>
      </c:forTokens>
    </nav>

    <div class="ms-auto flex items-center gap-3">
      <!-- Language (desktop) -->
      <button type="button" data-lang-toggle
              class="hidden h-10 items-center whitespace-nowrap rounded-full border border-hk-strong bg-white px-4 text-sm font-medium text-hk-ink transition hover:bg-hk-soft nav:flex"
              data-i18n-aria="lang.switchAria" aria-label="Switch to English">
        <span data-i18n="lang.switch">English</span>
      </button>

      <%-- Currency (desktop). Only on pages whose controller put today's rates in the model
           (home, products, product page) and only when the rates are known. Display only: see currency.js --%>
      <c:if test="${showCurrency}">
        <div class="hk-cur relative hidden nav:block">
          <select data-currency-select data-jod="${jodRate}" data-usd="${usdRate}" data-eur="${eurRate}"
                  class="h-10 w-[104px] cursor-pointer appearance-none rounded-full border border-hk-line bg-white px-3 text-sm font-medium text-hk-ink transition hover:bg-hk-soft"
                  data-i18n-aria="nav.currency" aria-label="العملة">
            <option value="ILS" data-i18n="currency.ILS">شيكل (₪)</option>
            <option value="JOD" data-i18n="currency.JOD">دينار أردني (JOD)</option>
            <option value="USD" data-i18n="currency.USD">دولار أمريكي ($)</option>
            <option value="EUR" data-i18n="currency.EUR">يورو (€)</option>
          </select>
          <%-- Short label in the closed box ("€ EUR"), picked by CSS from the chosen option: see .hk-cur in site.css --%>
          <span class="hk-cur-label pointer-events-none absolute inset-y-0 start-3 flex items-center text-sm font-medium text-hk-ink" aria-hidden="true"></span>
          <svg class="pointer-events-none absolute end-3 top-1/2 h-3.5 w-3.5 -translate-y-1/2 text-hk-ink" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
        </div>
      </c:if>

      <!-- Cart: round icon only, the count sits on its top corner (desktop and mobile). Buyers and sellers (not the admin). -->
      <c:if test="${not isAdmin}">
      <a href="${ctx}/cart" class="relative grid h-11 w-11 shrink-0 place-items-center rounded-full bg-hk-ink text-white transition hover:bg-hk-green"
         data-i18n-aria="nav.cart" aria-label="السلة">
        <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M5 8h14l-1 12H6z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>
        </svg>
        <span id="cartCount" class="absolute -end-1 -top-1 grid h-[18px] min-w-[18px] place-items-center rounded-full bg-hk-honey px-1 text-[11px] font-bold leading-none text-hk-ink">${cartCount}</span>
      </a>
      </c:if>

      <c:choose>
        <c:when test="${signedIn}">
                <%-- Notifications: visible to logged-in buyers and sellers --%>
      <c:if test="${signedIn}">
        <div id="notificationArea"
             class="relative shrink-0"
             data-context="${ctx}"
             data-csrf-name="${_csrf.parameterName}"
             data-csrf-token="${_csrf.token}">

          <button id="notificationToggle"
                  type="button"
                  class="relative grid h-11 w-11 place-items-center rounded-full border border-hk-strong bg-white text-hk-ink transition hover:bg-hk-soft"
                  aria-label="الإشعارات"
                  aria-expanded="false"
                  aria-controls="notificationDropdown">

            <svg class="h-5 w-5" viewBox="0 0 24 24"
                 fill="none" stroke="currentColor" stroke-width="1.8"
                 stroke-linecap="round" stroke-linejoin="round"
                 aria-hidden="true">
              <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"/>
              <path d="M10 21h4"/>
            </svg>

            <span id="notificationBadge"
                  class="absolute -end-1 -top-1 hidden min-w-[18px] rounded-full bg-red-600 px-1 text-center text-[11px] font-bold leading-[18px] text-white">
              0
            </span>
          </button>

          <div id="notificationDropdown"
               class="hk-card absolute end-0 top-[52px] z-50 hidden w-[320px] max-w-[85vw] overflow-hidden">

            <div class="flex items-center justify-between border-b border-hk-line px-4 py-3">
              <h3 class="font-semibold text-hk-ink">الإشعارات</h3>
              <span id="notificationHeaderCount"
                    class="text-xs text-hk-text">0 غير مقروء</span>
            </div>

            <div id="notificationList"
                 class="max-h-[350px] overflow-y-auto">
              <p class="p-5 text-center text-sm text-hk-text">
                لا توجد إشعارات حالياً
              </p>
            </div>
          </div>
        </div>
      </c:if>
          <!-- Account menu (desktop): opens «ملفي الشخصي» + «تسجيل الخروج». <details> works without JavaScript. -->
          <details class="relative hidden nav:block">
            <summary class="flex h-10 cursor-pointer list-none items-center gap-2 whitespace-nowrap rounded-full border border-hk-strong bg-white pe-3 ps-[5px] text-sm font-medium text-hk-ink transition hover:bg-hk-soft [&::-webkit-details-marker]:hidden">
              <span class="grid h-[30px] w-[30px] place-items-center rounded-full bg-hk-pale text-[13px] font-semibold text-hk-ink" aria-hidden="true"><c:out value="${fn:substring(sessionScope.userName, 0, 1)}" /></span>
              <span class="hidden max-w-[9rem] truncate xl:inline" dir="auto"><c:out value="${sessionScope.userName}" /></span>
              <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
            </summary>
            <div class="hk-card absolute end-0 top-[48px] z-40 flex min-w-[210px] flex-col p-2">
              <%-- «ملفي الشخصي»: each role has its own profile page (BuyerController / SellerController) --%>
              <c:choose>
                <c:when test="${isAdmin}">
                  <a href="${ctx}/admin" class="flex h-11 items-center rounded-full px-4 text-[15px] font-medium text-hk-ink hover:bg-hk-soft" data-i18n="admin.menu.name">مدير الموقع</a>
                </c:when>
                <c:otherwise>
              <a href="${ctx}${isSeller ? '/seller/profile' : '/buyer/profile'}" class="flex h-11 items-center rounded-full px-4 text-[15px] font-medium text-hk-ink hover:bg-hk-soft" data-i18n="nav.myProfile"></a>
                </c:otherwise>
              </c:choose>
              <form action="${ctx}/logout" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <button type="submit" class="flex h-11 w-full items-center rounded-full px-4 text-[15px] font-medium text-hk-danger hover:bg-hk-pink" data-i18n="nav.logout"></button>
              </form>
            </div>
          </details>
        </c:when>
        <c:otherwise>
          <!-- Login / Register (desktop) -->
          <div class="hidden items-center gap-3 nav:flex">
            <a href="${ctx}/login" class="hk-btn hk-btn-secondary !min-h-10 !h-10 whitespace-nowrap !px-4 !text-sm" data-i18n="nav.login"></a>
            <a href="${ctx}/register" class="hk-btn hk-btn-primary !min-h-10 !h-10 whitespace-nowrap !px-4 !text-sm" data-i18n="nav.register"></a>
          </div>
        </c:otherwise>
      </c:choose>

      <!-- Menu button (mobile) -->
      <button id="menuToggle" type="button" aria-expanded="false" aria-controls="mobileMenu"
              class="${iconBtn} nav:hidden"
              data-i18n-aria="nav.menu" aria-label="Menu">
        <svg class="h-[22px] w-[22px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"/></svg>
      </button>
    </div>
  </div>

  <!-- Mobile menu (site.js shows / hides it) -->
  <nav id="mobileMenu" class="hidden flex-col gap-1 border-t border-hk-line px-5 pb-5 pt-2 text-[15px] nav:hidden" data-i18n-aria="nav.mainMenu" aria-label="Main menu">
    <c:forTokens var="navItem" delims="," items="${navItems}">
      <c:set var="navParts" value="${fn:split(navItem, ':')}" />
      <c:if test="${navParts[0] == 'purchases'}"><span class="mx-4 my-1 h-px bg-hk-line" aria-hidden="true"></span></c:if>
      <a href="${ctx}${navParts[1]}" class="flex items-center gap-2 rounded-full px-4 py-2.5 ${activeNav == navParts[0] ? 'bg-hk-soft font-semibold text-hk-green' : 'text-hk-text'}" ${activeNav == navParts[0] ? 'aria-current="page"' : ''}>
        <span data-i18n="${navParts[2]}"></span>
        <c:if test="${navParts[0] == 'sellerOrders' and newOrderCount > 0}"><span class="min-w-5 rounded-full bg-hk-honey px-1.5 text-center text-xs font-semibold leading-5 text-hk-ink">${newOrderCount}</span></c:if>
      </a>
    </c:forTokens>

    <div class="mt-2 grid grid-cols-2 gap-2.5">
      <c:choose>
        <c:when test="${signedIn}">
          <a href="${ctx}${isAdmin ? '/admin' : '/dashboard'}" class="hk-btn hk-btn-secondary hk-btn-sm" data-i18n="${isAdmin ? 'admin.menu.name' : 'nav.myAccount'}"></a>
          <form action="${ctx}/logout" method="post">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <button type="submit" class="hk-btn hk-btn-sm w-full border-hk-danger bg-white text-hk-danger" data-i18n="nav.logout"></button>
          </form>
        </c:when>
        <c:otherwise>
          <a href="${ctx}/login" class="hk-btn hk-btn-secondary hk-btn-sm" data-i18n="nav.login"></a>
          <a href="${ctx}/register" class="hk-btn hk-btn-primary hk-btn-sm" data-i18n="nav.register"></a>
        </c:otherwise>
      </c:choose>
    </div>
    <button type="button" data-lang-toggle class="hk-btn hk-btn-secondary hk-btn-sm mt-1.5">
      <span data-i18n="lang.switch">English</span>
    </button>
    <%-- Currency (mobile): same list as on desktop, currency.js keeps both in sync --%>
    <c:if test="${showCurrency}">
      <select data-currency-select data-jod="${jodRate}" data-usd="${usdRate}" data-eur="${eurRate}"
              class="mt-1.5 h-[42px] cursor-pointer rounded-full border border-hk-strong bg-white px-4 text-center text-sm text-hk-ink"
              data-i18n-aria="nav.currency" aria-label="العملة">
        <option value="ILS" data-i18n="currency.ILS">شيكل (₪)</option>
        <option value="JOD" data-i18n="currency.JOD">دينار أردني (JOD)</option>
        <option value="USD" data-i18n="currency.USD">دولار أمريكي ($)</option>
        <option value="EUR" data-i18n="currency.EUR">يورو (€)</option>
      </select>
    </c:if>
  </nav>
</header>
