<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Checkout stepper (cart and checkout pages). 4 equal steps:
    ١ السلة · ٢ التوصيل والعنوان · ٣ الدفع · ٤ المراجعة

  Set before including:
    ${checkoutStep} – the current step, 1 to 4

  Each step = a numbered circle + a label, joined by a line to the step before.
    done    (before the current step): green circle with ✓, green line
    current:                           white circle with a honey ring, green line, bold label
    future:                            white circle with a grey ring, light line
  Not included on the empty-cart and confirmation screens.
--%>
<ol class="flex items-start rounded-[24px] bg-white px-2 py-5 shadow-card sm:px-6" aria-label="خطوات الشراء">
  <%-- number:Arabic digit:label --%>
  <c:forTokens var="entry" delims="," items="1:١:السلة,2:٢:التوصيل والعنوان,3:٣:الدفع,4:٤:المراجعة">
    <c:set var="stepNum" value="${fn:substringBefore(entry, ':')}" />
    <c:set var="stepRest" value="${fn:substringAfter(entry, ':')}" />
    <c:set var="stepDone" value="${stepNum lt checkoutStep}" />
    <c:set var="stepCurrent" value="${stepNum == checkoutStep}" />
    <li class="relative flex flex-1 flex-col items-center gap-2 text-center" ${stepCurrent ? 'aria-current="step"' : ''}>
      <c:if test="${stepNum gt 1}">
        <span class="absolute -start-1/2 top-[17px] h-0.5 w-full ${stepDone or stepCurrent ? 'bg-hk-green' : 'bg-hk-divider'}" aria-hidden="true"></span>
      </c:if>
      <span class="relative grid h-9 w-9 shrink-0 place-items-center rounded-full text-sm font-semibold
                   ${stepDone ? 'bg-hk-green text-white' : stepCurrent ? 'bg-white text-hk-ink ring-4 ring-hk-honey' : 'bg-white text-hk-muted ring-1 ring-hk-strong'}">
        <c:choose>
          <c:when test="${stepDone}">
            <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg>
            <span class="sr-only">مكتملة:</span>
          </c:when>
          <c:otherwise>${fn:substringBefore(stepRest, ':')}</c:otherwise>
        </c:choose>
      </span>
      <span class="px-1 text-xs leading-snug sm:text-sm ${stepCurrent ? 'font-semibold text-hk-ink' : 'text-hk-muted'}">${fn:substringAfter(stepRest, ':')}</span>
    </li>
  </c:forTokens>
</ol>
