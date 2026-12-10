<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Desktop-only green panel: tatreez bands, cross row and the welcome text.
     Uses ${promoKey}: reads the i18n keys <promoKey>.title, .item1, .item2, .item3 --%>
  <aside class="hk-on-green relative hidden flex-col overflow-hidden lg:sticky lg:top-0 lg:flex lg:h-screen">
    <div class="hk-band-green" aria-hidden="true"></div>
    <svg class="hk-motif-bg !text-honey" style="top: 64px; inset-inline-end: 48px; width: 150px; height: 150px;" aria-hidden="true" focusable="false"><use href="#hk-cross"/></svg>
    <svg class="hk-motif-bg !text-honey" style="bottom: 72px; inset-inline-start: 40px; width: 90px; height: 90px;" aria-hidden="true" focusable="false"><use href="#hk-cross"/></svg>

    <div class="flex flex-1 flex-col items-center justify-center px-12 py-16 text-center">
      <div class="hk-cross-row" aria-hidden="true">
        <c:forEach begin="1" end="7"><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg></c:forEach>
      </div>
      <h2 class="hk-h2 mt-6 max-w-md" data-i18n="${promoKey}.title"></h2>
      <div class="hk-ornament mt-4" aria-hidden="true"><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg></div>

      <ul class="hk-cross-list mt-4 w-full max-w-sm text-start text-[16px]">
        <c:forEach var="i" begin="1" end="3">
          <li>
            <svg class="hk-cross" aria-hidden="true" focusable="false"><use href="#hk-cross"/></svg>
            <span data-i18n="${promoKey}.item${i}"></span>
          </li>
        </c:forEach>
      </ul>
    </div>

    <div class="hk-band-green" aria-hidden="true"></div>
  </aside>
