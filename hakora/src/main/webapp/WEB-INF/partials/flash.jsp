<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Success / error message after a redirect (RedirectAttributes.addFlashAttribute("success" | "error", ...)). --%>
<c:if test="${not empty success}">
  <div role="status" class="flex items-center gap-2 rounded-2xl bg-pale px-4 py-3 font-medium text-green-ink">
    <svg class="h-5 w-5 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg>
    <c:out value="${success}" />
  </div>
</c:if>
<c:if test="${not empty error}">
  <div role="alert" class="flex items-center gap-2 rounded-2xl border border-danger/30 bg-danger/10 px-4 py-3 font-medium text-danger">
    <svg class="h-5 w-5 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
    <c:out value="${error}" />
  </div>
</c:if>
