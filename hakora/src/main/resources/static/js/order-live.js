/* Live order status for the buyer (AJAX).
 *
 * Every few seconds this script asks the server (GET /buyer/orders/live?ids=...) for the status of the
 * orders shown on the page. When the seller changed one, the badge is updated – and on the order page also
 * the «مراحل الطلب» timeline and the cancel box – without a page refresh.
 *
 * It works on any page that shows badges from status-badge.tag (they carry data-live-badge = order id,
 * data-status and data-group). Orders that are already finished (done / cancelled) are not asked about,
 * and when no order is active the script does nothing at all.
 */
(function () {
  const liveUrl = document.currentScript.dataset.url;   // set on the <script> tag: ${ctx}/buyer/orders/live
  const POLL_MS = 3000;                                  // how often to ask (milliseconds)

  // Badge colours: the same classes as status-badge.tag
  const BADGE = 'inline-flex items-center whitespace-nowrap rounded-full px-3 text-[13px] font-semibold leading-7 ';
  const COLORS = {
    pending: 'bg-[#F2C078] text-[#292D27]',
    active: 'bg-[#E3F0E8] text-[#1E4433]',
    done: 'bg-[#285943] text-white',
    cancelled: 'bg-[#A63A2E]/10 text-[#A63A2E]',
  };

  // The orders on this page that are still active (the others can't change any more)
  let ids = [...new Set([...document.querySelectorAll('[data-live-badge][data-group="active"]')]
    .map((badge) => badge.dataset.liveBadge))];
  if (!ids.length) return;

  /* ---------- Drawing ---------- */

  const CHECK = '<svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg>';
  const CROSS = '<svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg>';

  /** One <li> of the timeline – the same markup and classes as in buyer-order.jsp (the labels are fixed texts from OrderStatus.java). */
  function stepHtml(st, isLast) {
    let dot;
    let inside;
    if (st.stopped) {
      dot = 'bg-[#A63A2E] text-white';
      inside = CROSS;
    } else if (st.done) {
      dot = 'bg-[#285943] text-white';
      inside = CHECK + '<span class="sr-only">تمّت:</span>';
    } else if (st.current) {
      dot = 'bg-[#F2C078] text-[#292D27] ring-4 ring-[#F2C078]/30';
      inside = st.number;
    } else {
      dot = 'border-2 border-[#D5E6DC] bg-white text-[#5C6157]';
      inside = st.number;
    }
    const text = st.stopped ? 'font-bold text-[#A63A2E]' : st.current ? 'font-bold' : st.done ? '' : 'text-[#5C6157]';
    const line = isLast ? '' : '<span class="min-h-6 w-0.5 flex-1 ' + (st.done ? 'bg-[#285943]' : 'bg-[#D5E6DC]') + '" aria-hidden="true"></span>';
    return '<li class="flex gap-3"' + (st.current ? ' aria-current="step"' : '') + '>'
      + '<span class="flex flex-col items-center">'
      + '<span class="grid h-8 w-8 shrink-0 place-items-center rounded-full text-sm font-bold ' + dot + '">' + inside + '</span>'
      + line
      + '</span>'
      + '<span class="pb-5 pt-1 leading-snug ' + text + '">' + st.label + '</span>'
      + '</li>';
  }

  /** Shows one order's new status everywhere on the page. */
  function show(order) {
    let changed = false;
    document.querySelectorAll('[data-live-badge="' + order.id + '"]').forEach((badge) => {
      if (badge.dataset.status === order.status) return;    // nothing new
      badge.textContent = order.label;
      badge.className = BADGE + (order.status === 'PENDING' ? COLORS.pending : COLORS[order.group]);
      badge.dataset.status = order.status;
      badge.dataset.group = order.group;
      changed = true;
    });
    if (!changed) return;

    // Only on the order page:
    const steps = document.querySelector('[data-live-steps="' + order.id + '"]');
    if (steps) {
      steps.innerHTML = order.steps.map((st, i) => stepHtml(st, i === order.steps.length - 1)).join('');
    }
    if (!order.cancellable) {                                // the seller answered: the buyer can't cancel any more
      const box = document.querySelector('[data-live-cancel="' + order.id + '"]');
      if (box) box.remove();
    }
  }

  /* ---------- Asking the server ---------- */

  let timer = null;
  let busy = false;

  function schedule() {
    clearTimeout(timer);
    if (ids.length) timer = setTimeout(check, POLL_MS);
  }

  async function check() {
    if (busy) return;
    if (document.hidden) {            // the tab is in the background: don't ask now, ask again later
      schedule();
      return;
    }
    busy = true;
    try {
      const res = await fetch(liveUrl + '?ids=' + ids.join(','), {
        headers: { 'X-Requested-With': 'XMLHttpRequest' },   // tells the server this is a background request
        credentials: 'same-origin',
      });
      if (res.status === 401) {       // signed out: stop asking
        ids = [];
        return;
      }
      if (res.ok) {
        const orders = await res.json();
        orders.forEach(show);
        // finished orders can't change any more: stop asking about them
        const stillActive = orders.filter((o) => o.group === 'active').map((o) => String(o.id));
        ids = ids.filter((id) => stillActive.includes(id));
      }
    } catch (e) {
      // no connection for a moment: try again next time
    } finally {
      busy = false;
    }
    schedule();
  }

  // When the buyer comes back to the tab, ask right away.
  document.addEventListener('visibilitychange', () => {
    if (!document.hidden && ids.length) {
      clearTimeout(timer);
      check();
    }
  });

  schedule();
})();