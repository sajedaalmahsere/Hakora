<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Site footer (all store pages).
  Lists ${categories} when the page has them, otherwise links to all products.
  Account links follow the login state (sessionScope.userId).
--%>
<footer class="hk-footer hk-on-ink">
  <div class="hk-band-ink" aria-hidden="true"></div>

  <div class="hk-container">
    <div class="hk-footer-grid">

      <!-- Brand -->
      <div class="hk-footer-about">
        <span class="hk-footer-brand" data-i18n="brand.name">حاكورة</span>
        <p class="mt-3 max-w-xs text-[15px] leading-7" data-i18n="site.footer.desc"></p>
        <div class="mt-5 flex gap-2.5">
          <a href="#" aria-label="Facebook" class="hk-footer-social">
            <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M14 8h3V4h-3a4 4 0 0 0-4 4v2H7v4h3v7h4v-7h3l1-4h-4V8z"/></svg>
          </a>
          <a href="#" aria-label="Instagram" class="hk-footer-social">
            <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="1" fill="currentColor"/></svg>
          </a>
          <a href="#" aria-label="WhatsApp" class="hk-footer-social">
            <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M4 20l1.3-4A8 8 0 1 1 8 18.7z"/><path d="M9 9c0 3 3 6 6 6l1-1.5-2-1-1 1c-1-.5-2-1.5-2.5-2.5l1-1-1-2z"/></svg>
          </a>
        </div>
      </div>

      <!-- Browse -->
      <nav class="hk-footer-col" data-i18n-aria="site.footer.browse" aria-label="Browse">
        <span class="hk-footer-title" data-i18n="site.footer.browse"></span>
        <a href="${ctx}/" data-i18n="nav.home"></a>
        <a href="${ctx}/products" data-i18n="nav.products"></a>
        <a href="${ctx}/#about" data-i18n="nav.about"></a>
        <a href="${ctx}/vision" data-i18n="nav.vision"></a>
      </nav>

      <!-- Categories -->
      <nav class="hk-footer-col" data-i18n-aria="nav.categories" aria-label="Categories">
        <span class="hk-footer-title" data-i18n="nav.categories"></span>
        <c:forEach var="cat" items="${categories}">
          <a href="${ctx}/products?category=${cat.id}"><c:out value="${cat.name}" /></a>
        </c:forEach>
        <c:if test="${empty categories}">
          <a href="${ctx}/products" data-i18n="nav.products"></a>
        </c:if>
      </nav>

      <!-- Account + contact -->
      <div class="hk-footer-col">
        <span class="hk-footer-title" data-i18n="site.footer.account"></span>
        <c:choose>
          <c:when test="${not empty sessionScope.userId}">
            <a href="${ctx}/dashboard" data-i18n="nav.dashboard"></a>
            <a href="${ctx}/cart" data-i18n="nav.cart"></a>
            <a href="${ctx}/logout" data-i18n="nav.logout"></a>
          </c:when>
          <c:otherwise>
            <a href="${ctx}/login" data-i18n="nav.login"></a>
            <a href="${ctx}/register" data-i18n="nav.register"></a>
            <a href="${ctx}/cart" data-i18n="nav.cart"></a>
          </c:otherwise>
        </c:choose>
        <%-- TODO: put the real contact email / phone here --%>
        <span class="mt-2"><span data-i18n="site.footer.email"></span>: [EMAIL]</span>
        <span><span data-i18n="site.footer.phone"></span>: <span dir="ltr">[PHONE]</span></span>
        <span data-i18n="site.footer.location"></span>
      </div>
    </div>

    <div class="hk-footer-bottom">
      <span data-i18n="site.footer.copy"></span>
      <button type="button" data-lang-toggle class="hk-footer-lang"
              data-i18n-aria="lang.switchAria" aria-label="Switch to English">
        <span data-i18n="lang.switch">English</span>
      </button>
    </div>
  </div>
</footer>
