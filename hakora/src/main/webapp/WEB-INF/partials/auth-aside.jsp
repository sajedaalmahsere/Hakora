<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Desktop-only illustration side with the promo card.
     Uses ${promoKey}: reads the i18n keys <promoKey>.title, .item1, .item2, .item3 --%>
  <aside class="relative hidden overflow-hidden lg:sticky lg:top-0 lg:block lg:h-screen">
    <img src="${ctx}/img/auth-illustration.svg" alt="" class="absolute inset-0 h-full w-full object-cover object-bottom">

    <div class="absolute start-10 top-10 max-w-sm rounded-2xl bg-white/95 p-6 shadow-card backdrop-blur">
      <h2 class="heading text-xl font-bold text-brand-800" data-i18n="${promoKey}.title"></h2>
      <ul class="mt-4 space-y-3 text-sm text-brand-700">
        <c:forEach var="i" begin="1" end="3">
          <li class="flex items-start gap-3">
            <span class="mt-0.5 grid h-5 w-5 shrink-0 place-items-center rounded-full bg-brand-100 text-brand-700">
              <svg class="h-3 w-3" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg>
            </span>
            <span data-i18n="${promoKey}.item${i}"></span>
          </li>
        </c:forEach>
      </ul>
    </div>
  </aside>
