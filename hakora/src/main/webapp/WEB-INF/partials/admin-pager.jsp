<%@ page pageEncoding="UTF-8" %>
<%--
  «عرض X–Y من N» and «السابق / التالي» under the long admin lists (20 rows per page).
  The including page sets:
    pageInfo   AdminPageInfo (page, totalPages, from, to, total, hasPrevious, hasNext) – from the server
    pagerBase  the list URL with every chosen filter, without "page" (made with <c:url>, so it always has a "?")
  Nothing is shown when the list is empty.
--%>
<c:if test="${pageInfo.total > 0}">
  <nav class="flex flex-wrap items-center justify-between gap-3" aria-label="الصفحات" data-i18n-aria="admin.pager.aria">
    <p class="text-sm text-hk-muted"><span data-i18n="admin.pager.showing">عرض</span> <bdi dir="ltr">${pageInfo.from}–${pageInfo.to}</bdi> <span data-i18n="admin.pager.of">من</span> ${pageInfo.total}</p>
    <c:if test="${pageInfo.totalPages > 1}">
      <div class="flex items-center gap-2">
        <c:choose>
          <c:when test="${pageInfo.hasPrevious}">
            <a href="${pagerBase}&page=${pageInfo.page - 1}" rel="prev" class="inline-flex min-h-10 items-center rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft" data-i18n="admin.pager.prev">السابق</a>
          </c:when>
          <c:otherwise>
            <span class="inline-flex min-h-10 items-center rounded-full border border-hk-divider px-4 text-sm font-semibold text-hk-muted opacity-60" aria-disabled="true" data-i18n="admin.pager.prev">السابق</span>
          </c:otherwise>
        </c:choose>
        <span class="text-sm text-hk-muted"><bdi dir="ltr">${pageInfo.page} / ${pageInfo.totalPages}</bdi></span>
        <c:choose>
          <c:when test="${pageInfo.hasNext}">
            <a href="${pagerBase}&page=${pageInfo.page + 1}" rel="next" class="inline-flex min-h-10 items-center rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft" data-i18n="admin.pager.next">التالي</a>
          </c:when>
          <c:otherwise>
            <span class="inline-flex min-h-10 items-center rounded-full border border-hk-divider px-4 text-sm font-semibold text-hk-muted opacity-60" aria-disabled="true" data-i18n="admin.pager.next">التالي</span>
          </c:otherwise>
        </c:choose>
      </div>
    </c:if>
  </nav>
</c:if>
