<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Site header (all store pages). Include right after <body>.

  Set before including:
    ${activeNav}  – which link is highlighted: home | products | vision

  Reads from the session (set by the backend after login):
    sessionScope.userId     – present when signed in
    sessionScope.userName   – shown next to the avatar
    sessionScope.cartCount  – number on the cart badge (0 if missing); kept up to date by CartService

  Desktop (>= 1080px): nav links | brand (centred) | tools.
  Smaller screens: brand | tools + menu button; the menu (#mobileMenu) is opened by site.js.
--%>
<%@ include file="/WEB-INF/partials/motifs.jsp" %>
<c:set var="signedIn" value="${not empty sessionScope.userId}" />
<%-- isSeller is also used by home.jsp (hides «ابدأ البيع معنا» for sellers) --%>
<c:set var="isSeller" value="${signedIn and sessionScope.userRole == 'SELLER'}" />
<c:set var="cartCount" value="${empty sessionScope.cartCount ? 0 : sessionScope.cartCount}" />

<header class="hk-header">
  <div class="hk-container hk-header-bar">

    <!-- Nav links (desktop) -->
    <nav class="hk-nav" data-i18n-aria="nav.mainMenu" aria-label="Main menu">
      <a href="${ctx}/" ${activeNav == 'home' ? 'aria-current="page"' : ''} data-i18n="nav.home"></a>
      <a href="${ctx}/products" ${activeNav == 'products' ? 'aria-current="page"' : ''} data-i18n="nav.products"></a>
      <a href="${ctx}/#about" data-i18n="nav.about"></a>
      <a href="${ctx}/vision" ${activeNav == 'vision' ? 'aria-current="page"' : ''} data-i18n="nav.vision"></a>
    </nav>

    <!-- Brand -->
    <a href="${ctx}/" class="hk-brand">
      <span class="hk-brand-mark">
        <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/>
        </svg>
      </span>
      <span class="hk-brand-name" data-i18n="brand.name">حاكورة</span>
    </a>

    <!-- Tools -->
    <div class="hk-tools">
      <button type="button" data-lang-toggle class="hk-lang hk-desktop-only"
              data-i18n-aria="lang.switchAria" aria-label="Switch to English">
        <span data-i18n="lang.switch">English</span>
      </button>

      <a href="${ctx}/products#q" class="hk-icon-btn" data-i18n-aria="nav.search" aria-label="Search">
        <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true">
          <circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/>
        </svg>
      </a>

      <a href="${ctx}/cart" class="hk-icon-btn relative">
        <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/>
        </svg>
        <span class="sr-only" data-i18n="nav.cart"></span>
        <span id="cartCount" class="hk-count">${cartCount}</span>
      </a>

      <c:choose>
        <c:when test="${signedIn}">
          <a href="${ctx}/dashboard" class="hk-account hk-desktop-only">
            <span class="hk-avatar" aria-hidden="true"><c:out value="${fn:substring(sessionScope.userName, 0, 1)}" /></span>
            <span class="hk-account-name"><c:out value="${sessionScope.userName}" /></span>
          </a>
          <a href="${ctx}/logout" class="hk-header-link hk-desktop-only" data-i18n="nav.logout"></a>
        </c:when>
        <c:otherwise>
          <a href="${ctx}/login" class="hk-header-link hk-desktop-only" data-i18n="nav.login"></a>
          <a href="${ctx}/register" class="hk-btn hk-btn-primary hk-btn-sm hk-desktop-only" data-i18n="nav.register"></a>
        </c:otherwise>
      </c:choose>

      <!-- Menu button (tablet / mobile) -->
      <button id="menuToggle" type="button" aria-expanded="false" aria-controls="mobileMenu"
              class="hk-icon-btn hk-menu-btn" data-i18n-aria="nav.menu" aria-label="Menu">
        <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"/></svg>
      </button>
    </div>
  </div>

  <!-- Menu (tablet / mobile) -->
  <nav id="mobileMenu" class="hk-mobile-menu hidden flex-col" data-i18n-aria="nav.mainMenu" aria-label="Main menu">
    <div class="hk-container">
      <a href="${ctx}/" class="hk-mobile-link" ${activeNav == 'home' ? 'aria-current="page"' : ''} data-i18n="nav.home"></a>
      <a href="${ctx}/products" class="hk-mobile-link" ${activeNav == 'products' ? 'aria-current="page"' : ''} data-i18n="nav.products"></a>
      <a href="${ctx}/#about" class="hk-mobile-link" data-i18n="nav.about"></a>
      <a href="${ctx}/vision" class="hk-mobile-link" ${activeNav == 'vision' ? 'aria-current="page"' : ''} data-i18n="nav.vision"></a>

      <c:if test="${signedIn}">
        <p class="hk-mobile-user">
          <span class="hk-avatar" aria-hidden="true"><c:out value="${fn:substring(sessionScope.userName, 0, 1)}" /></span>
          <c:out value="${sessionScope.userName}" />
        </p>
      </c:if>

      <div class="mt-5 grid grid-cols-2 gap-3">
        <c:choose>
          <c:when test="${signedIn}">
            <a href="${ctx}/dashboard" class="hk-btn hk-btn-primary" data-i18n="nav.myAccount"></a>
            <a href="${ctx}/logout" class="hk-btn hk-btn-secondary" data-i18n="nav.logout"></a>
          </c:when>
          <c:otherwise>
            <a href="${ctx}/login" class="hk-btn hk-btn-secondary" data-i18n="nav.login"></a>
            <a href="${ctx}/register" class="hk-btn hk-btn-primary" data-i18n="nav.register"></a>
          </c:otherwise>
        </c:choose>
      </div>
      <button type="button" data-lang-toggle class="hk-btn hk-btn-secondary mt-3 w-full"
              data-i18n-aria="lang.switchAria" aria-label="Switch to English">
        <span data-i18n="lang.switch">English</span>
      </button>
    </div>
  </nav>
</header>
