<%@ tag pageEncoding="UTF-8" body-content="empty" description="Order tracker: the row of numbered steps" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Usage:
    <hk:order-track steps="${steps}" variant="buyer" liveId="${order.id}" />   (buyer-order.jsp)
    <hk:order-track steps="${steps}" variant="seller" />                       (seller-order.jsp, admin-order.jsp)

  steps comes from OrderService (getTimeline / getBuyerTimeline): a list of OrderStep.
  The two variants keep the look each page had before:
    buyer   a red "stopped" step for a cancelled order, and data-live-steps so order-live.js
            can redraw the steps when the status changes (order-live.js has its own copy of this <li>)
    seller  the line «الحالة الحالية» under the current step
  Done steps show a green ✓, the current step its number in a honey ring.
--%>
<%@ attribute name="steps" required="true" type="java.util.List" %>
<%@ attribute name="variant" required="true" %>
<%@ attribute name="liveId" required="false" %>
<c:choose>
  <c:when test="${variant == 'buyer'}">
        <div class="-mx-1 overflow-x-auto pb-1">
          <ol class="flex" data-live-steps="${liveId}">
            <c:forEach var="st" items="${steps}" varStatus="loop">
              <c:choose>
                <c:when test="${st.stopped}"><c:set var="dotCls" value="bg-hk-danger text-white" /></c:when>
                <c:when test="${st.done}"><c:set var="dotCls" value="bg-hk-green text-white" /></c:when>
                <c:when test="${st.current}"><c:set var="dotCls" value="bg-white text-hk-ink ring-4 ring-hk-honey" /></c:when>
                <c:otherwise><c:set var="dotCls" value="bg-white text-hk-muted ring-1 ring-hk-strong" /></c:otherwise>
              </c:choose>
              <li class="relative flex min-w-[68px] flex-1 flex-col items-center gap-2 text-center" ${st.current ? 'aria-current="step"' : ''}>
                <c:if test="${not loop.first}"><span class="absolute -start-1/2 top-[17px] h-0.5 w-full ${st.done or st.current or st.stopped ? 'bg-hk-green' : 'bg-hk-divider'}" aria-hidden="true"></span></c:if>
                <span class="relative grid h-9 w-9 shrink-0 place-items-center rounded-full text-sm font-semibold ${dotCls}">
                  <c:choose>
                    <c:when test="${st.stopped}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg></c:when>
                    <c:when test="${st.done}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg><span class="sr-only">تمّت:</span></c:when>
                    <c:otherwise>${st.number}</c:otherwise>
                  </c:choose>
                </span>
                <span class="px-1 text-xs leading-snug sm:text-[13px] ${st.stopped ? 'font-semibold text-hk-danger' : st.current ? 'font-semibold text-hk-ink' : st.done ? 'text-hk-text' : 'text-hk-muted'}"><c:out value="${st.label}" /></span>
              </li>
            </c:forEach>
          </ol>
        </div>
  </c:when>
  <c:otherwise>
            <div class="-mx-1 overflow-x-auto pb-1">
              <ol class="flex">
                <c:forEach var="st" items="${steps}" varStatus="loop">
                  <li class="relative flex min-w-[68px] flex-1 flex-col items-center gap-2 text-center" ${st.current ? 'aria-current="step"' : ''}>
                    <c:if test="${not loop.first}"><span class="absolute -start-1/2 top-[17px] h-0.5 w-full ${st.done or st.current ? 'bg-hk-green' : 'bg-hk-divider'}" aria-hidden="true"></span></c:if>
                    <span class="relative grid h-9 w-9 shrink-0 place-items-center rounded-full text-sm font-semibold
                                 ${st.done ? 'bg-hk-green text-white' : st.current ? 'bg-white text-hk-ink ring-4 ring-hk-honey' : 'bg-white text-hk-muted ring-1 ring-hk-strong'}">
                      <c:choose><c:when test="${st.done}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg><span class="sr-only">تمّت</span></c:when><c:otherwise>${st.number}</c:otherwise></c:choose>
                    </span>
                    <span class="flex flex-col px-1 text-xs leading-snug sm:text-[13px]">
                      <span class="${st.current ? 'font-semibold text-hk-ink' : st.done ? 'text-hk-text' : 'text-hk-muted'}"><c:out value="${st.label}" /></span>
                      <c:if test="${st.current}"><span class="text-[11px] text-hk-muted">الحالة الحالية</span></c:if>
                    </span>
                  </li>
                </c:forEach>
              </ol>
            </div>
  </c:otherwise>
</c:choose>
