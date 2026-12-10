<%@ tag pageEncoding="UTF-8" body-content="empty" description="Message box shown above a form: red error (default) or green success (renders nothing when key is empty)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Usage: <hk:alert key="${loginError}" />
         <hk:alert key="login.loggedOut" type="success" />
  key is an i18n key (e.g. err.badCredentials); plain text also works.
--%>
<%@ attribute name="key" %>
<%@ attribute name="type" description="error (default) | success" %>
<c:if test="${not empty key}">
  <c:choose>
    <c:when test="${type == 'success'}">
      <div role="status" class="mt-6 flex items-start gap-2 rounded-xl border border-brand-200 bg-brand-50 px-4 py-3 text-sm text-brand-800">
        <svg class="mt-0.5 h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
          <circle cx="12" cy="12" r="9"/><path d="m8 12 3 3 5-6"/>
        </svg>
        <span data-i18n="<c:out value='${key}'/>"><c:out value="${key}" /></span>
      </div>
    </c:when>
    <c:otherwise>
      <div role="alert" class="mt-6 flex items-start gap-2 rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
        <svg class="mt-0.5 h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
          <circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/>
        </svg>
        <span data-i18n="<c:out value='${key}'/>"><c:out value="${key}" /></span>
      </div>
    </c:otherwise>
  </c:choose>
</c:if>
