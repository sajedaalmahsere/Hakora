<%@ tag pageEncoding="UTF-8" body-content="empty" description="Order tracker «تتبع الطلب»: the row of numbered steps" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Usage:
    <hk:order-track steps="${steps}" liveId="${order.id}" />   (buyer-order.jsp: order-live.js redraws the steps)
    <hk:order-track steps="${steps}" />                        (seller-order.jsp, admin-order.jsp)

  steps comes from OrderService (getBuyerTimeline / getTimeline): a list of OrderStep. This tag only draws it.
  ONE look for every page:
    done      green circle with ✓
    current   white circle with its number and a full honey ring (ring-4), bold label, «الحالة الحالية» under it
    future    white circle, grey number, thin grey ring (ring-1)
    stopped   red circle with ✕ (only the buyer's cancelled order has this step)
  order-live.js (stepHtml) builds the SAME <li> markup when the status changes on the buyer page –
  change both together.

  Layout:
  - The scroll wrapper has padding on every side (px-2 pt-2 pb-1) so the honey ring is never cut
    (overflow-x:auto also clips top and bottom); -mx-2 cancels px-2 so the track stays aligned.
  - Every step has the same width (flex-1, at least 68px); circle centred, label centred under it;
    a long label wraps downwards and never moves the circles.
  - Each step except the first draws the line BEFORE it, from the edge of the previous circle to the edge of
    its own circle: the circle is 36px, so the line starts 18px after the previous centre (start: 18px − 50%)
    and is 36px shorter than a step. top 17px + 2px high = the middle of the circles.
    Green when the step is done / current, light grey otherwise.
  - Circles are z-10, lines z-0, so a line never paints over a circle.
  - start-* is a logical side: right in Arabic (RTL), left in English (LTR) – the same classes work for both.
--%>
<%@ attribute name="steps" required="true" type="java.util.List" %>
<%@ attribute name="liveId" required="false" %>
<div class="-mx-2 overflow-x-auto px-2 pb-1 pt-2">
  <ol class="flex"<c:if test="${not empty liveId}"> data-live-steps="${liveId}"</c:if>>
    <c:forEach var="st" items="${steps}" varStatus="loop">
      <c:choose>
        <c:when test="${st.stopped}"><c:set var="dotCls" value="bg-hk-danger text-white" /></c:when>
        <c:when test="${st.done}"><c:set var="dotCls" value="bg-hk-green text-white" /></c:when>
        <c:when test="${st.current}"><c:set var="dotCls" value="bg-white text-hk-ink ring-4 ring-hk-honey" /></c:when>
        <c:otherwise><c:set var="dotCls" value="bg-white text-hk-muted ring-1 ring-hk-strong" /></c:otherwise>
      </c:choose>
      <li class="relative flex min-w-[68px] flex-1 flex-col items-center gap-2 text-center" ${st.current ? 'aria-current="step"' : ''}>
        <c:if test="${not loop.first}"><span class="absolute start-[calc(18px-50%)] top-[17px] z-0 h-0.5 w-[calc(100%-36px)] ${st.done or st.current or st.stopped ? 'bg-hk-green' : 'bg-hk-divider'}" aria-hidden="true"></span></c:if>
        <span class="relative z-10 grid h-9 w-9 shrink-0 place-items-center rounded-full text-sm font-semibold ${dotCls}">
          <c:choose>
            <c:when test="${st.stopped}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg></c:when>
            <c:when test="${st.done}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg><span class="sr-only">تمّت</span></c:when>
            <c:otherwise>${st.number}</c:otherwise>
          </c:choose>
        </span>
        <span class="flex flex-col px-1 text-xs leading-snug sm:text-[13px]">
          <span class="${st.stopped ? 'font-semibold text-hk-danger' : st.current ? 'font-semibold text-hk-ink' : st.done ? 'text-hk-text' : 'text-hk-muted'}"><c:out value="${st.label}" /></span>
          <c:if test="${st.current and not st.stopped}"><span class="text-[11px] text-hk-muted">الحالة الحالية</span></c:if>
        </span>
      </li>
    </c:forEach>
  </ol>
</div>
