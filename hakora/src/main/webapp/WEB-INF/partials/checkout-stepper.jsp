<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Checkout stepper (cart and checkout pages). 4 equal steps:
    ١ السلة · ٢ التوصيل والعنوان · ٣ الدفع · ٤ المراجعة

  Set before including:
    ${checkoutStep} – the current step, 1 to 4

  Each step = a 6px bar + a numbered dot + a label.
    done    (before the current step): green bar, green dot with ✓
    current:                           green bar, honey dot, bold label
    future:                            #D5E6DC bar, light dot
  Not included on the empty-cart and confirmation screens.
--%>
<ol class="grid grid-cols-4 gap-2 sm:gap-3" aria-label="خطوات الشراء">
  <%-- number:Arabic digit:label --%>
  <c:forTokens var="entry" delims="," items="1:١:السلة,2:٢:التوصيل والعنوان,3:٣:الدفع,4:٤:المراجعة">
    <c:set var="stepNum" value="${fn:substringBefore(entry, ':')}" />
    <c:set var="stepRest" value="${fn:substringAfter(entry, ':')}" />
    <c:set var="stepDone" value="${stepNum lt checkoutStep}" />
    <c:set var="stepCurrent" value="${stepNum == checkoutStep}" />
    <li class="flex flex-col gap-2" ${stepCurrent ? 'aria-current="step"' : ''}>
      <span class="block h-1.5 rounded-full ${stepDone or stepCurrent ? 'bg-[#285943]' : 'bg-[#D5E6DC]'}" aria-hidden="true"></span>
      <span class="flex items-center gap-2">
        <span class="grid h-7 w-7 shrink-0 place-items-center rounded-full text-sm font-bold
                     ${stepDone ? 'bg-[#285943] text-white' : stepCurrent ? 'bg-[#F2C078] text-[#292D27]' : 'bg-[#EEF6F1] text-[#5C6157] ring-1 ring-[#D5E6DC]'}">
          <c:choose>
            <c:when test="${stepDone}">
              <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg>
              <span class="sr-only">مكتملة:</span>
            </c:when>
            <c:otherwise>${fn:substringBefore(stepRest, ':')}</c:otherwise>
          </c:choose>
        </span>
        <span class="text-xs sm:text-sm ${stepCurrent ? 'font-bold text-[#292D27]' : 'text-[#5C6157]'}">${fn:substringAfter(stepRest, ':')}</span>
      </span>
    </li>
  </c:forTokens>
</ol>
