<%@ tag pageEncoding="UTF-8" body-content="empty" description="Red error box shown above a form (renders nothing when key is empty)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Usage: <hk:alert key="${loginError}" />
  key is an i18n key (e.g. err.badCredentials); plain text also works.
--%>
<%@ attribute name="key" %>
<c:if test="${not empty key}">
  <div role="alert" class="mt-6 flex items-start gap-2 rounded-2xl border border-danger/30 bg-danger/10 px-4 py-3 text-[15px] font-medium text-danger">
    <svg class="mt-1 h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
      <circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/>
    </svg>
    <span data-i18n="<c:out value='${key}'/>"><c:out value="${key}" /></span>
  </div>
</c:if>
