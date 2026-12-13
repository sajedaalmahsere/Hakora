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
  const BADGE = 'hk-chip hk-dot ';
  const COLORS = {
    pending: 'bg-hk-honey text-hk-ink',
    active: 'bg-hk-pale text-hk-ink',
    done: 'bg-hk-green text-white',
    cancelled: 'bg-hk-pink text-hk-danger',
  };

  // The orders on this page that are still active (the others can't change any more)
  let ids = [...new Set([...document.querySelectorAll('[data-live-badge][data-group="active"]')]
    .map((badge) => badge.dataset.liveBadge))];
  if (!ids.length) return;

  /* ---------- Drawing ---------- */

  const CHECK = '<svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg>';
  const CROSS = '<svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg>';

  /** One <li> of the horizontal «تتبع الطلب» track – the same markup and classes as tags/order-track.tag
   *  (the labels are fixed texts from OrderStatus.java). The line before a step joins it to the step before,
   *  from circle edge to circle edge; circles are z-10, so a line never paints over a circle. */
  function stepHtml(st, isFirst) {
    let dot;
    let inside;
    if (st.stopped) {
      dot = 'bg-hk-danger text-white';
      inside = CROSS;
    } else if (st.done) {
      dot = 'bg-hk-green text-white';
      inside = CHECK + '<span class="sr-only">تمّت</span>';
    } else if (st.current) {
      dot = 'bg-white text-hk-ink ring-4 ring-hk-honey';
      inside = st.number;
    } else {
      dot = 'bg-white text-hk-muted ring-1 ring-hk-strong';
      inside = st.number;
    }
    const text = st.stopped ? 'font-semibold text-hk-danger' : st.current ? 'font-semibold text-hk-ink' : st.done ? 'text-hk-text' : 'text-hk-muted';
    const line = isFirst ? '' : '<span class="absolute start-[calc(18px-50%)] top-[17px] z-0 h-0.5 w-[calc(100%-36px)] '
      + (st.done || st.current || st.stopped ? 'bg-hk-green' : 'bg-hk-divider') + '" aria-hidden="true"></span>';
    return '<li class="relative flex min-w-[68px] flex-1 flex-col items-center gap-2 text-center"' + (st.current ? ' aria-current="step"' : '') + '>'
      + line
      + '<span class="relative z-10 grid h-9 w-9 shrink-0 place-items-center rounded-full text-sm font-semibold ' + dot + '">' + inside + '</span>'
      + '<span class="flex flex-col px-1 text-xs leading-snug sm:text-[13px]">'
      + '<span class="' + text + '">' + st.label + '</span>'
      + (st.current && !st.stopped ? '<span class="text-[11px] text-hk-muted">الحالة الحالية</span>' : '')
      + '</span>'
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
      steps.innerHTML = order.steps.map((st, i) => stepHtml(st, i === 0)).join('');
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