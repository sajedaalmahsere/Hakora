/* Hakoura pull-to-refresh (new design).
   The hand reaches down, grabs the page, pulls it, then the page reloads so the product list is fresh.
   - Desktop: click the "Refresh products" button.
   - Mobile: pull down while the page is scrolled to the very top (or tap the button).
   It only reloads the current page; it changes no data and calls no new endpoint. */
(function () {
  var box = document.getElementById('hkPtr');
  var btn = document.getElementById('hkPtrBtn');
  if (!box) return;
  var busy = false;
  function set(stage) { box.className = 'hk-ptr' + (stage ? ' hk-ptr--' + stage : ''); }
  function run() {
    if (busy) return;
    busy = true;
    var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (reduce) { window.location.reload(); return; }
    set('reach');
    setTimeout(function () { set('grab'); }, 900);
    setTimeout(function () { set('pull'); }, 1500);
    setTimeout(function () { set('done'); }, 2500);
    setTimeout(function () { window.location.reload(); }, 3100);
  }
  if (btn) btn.addEventListener('click', run);

  // Touch pull gesture (mobile)
  var startY = null;
  window.addEventListener('touchstart', function (e) {
    startY = (window.scrollY === 0 && e.touches.length === 1) ? e.touches[0].clientY : null;
  }, { passive: true });
  window.addEventListener('touchmove', function (e) {
    if (startY === null || busy) return;
    if (e.touches[0].clientY - startY > 90) { startY = null; run(); }
  }, { passive: true });
  window.addEventListener('touchend', function () { startY = null; }, { passive: true });
})();
