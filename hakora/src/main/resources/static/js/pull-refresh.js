/* Hakoura refresh hand (products page).
   When the page was opened by a browser REFRESH – F5, Ctrl+R, the reload button, or the phone
   browser's own pull-to-refresh – the hand reaches down, grabs the page, pulls it and says
   «تم تحديث المنتجات». The page is already fresh at that moment, so nothing is reloaded here.
   A normal visit (a link, typing the URL, the back button) shows nothing.
   It changes no data and calls no endpoint. The stages are CSS classes on #hkPtr (see site.css). */
(function () {
  var box = document.getElementById('hkPtr');
  if (!box) {
    return;
  }

  // Was this page opened by a reload? (Navigation Timing; the old API for older browsers)
  var nav = performance.getEntriesByType ? performance.getEntriesByType('navigation')[0] : null;
  var isReload = nav ? nav.type === 'reload'
                     : (performance.navigation && performance.navigation.type === 1);
  if (!isReload) {
    return;
  }

  // People who asked the system for less motion get no animation.
  var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (reduce) {
    return;
  }

  // The browser put the visitor back further down the page (where they were before the refresh):
  // the hand at the top would not be seen, and growing it would push the page around.
  if (window.scrollY > 0) {
    return;
  }

  // After a reload the browser keeps the content where it was ("scroll anchoring"): while the box at
  // the top grows, it would scroll the page down by the same amount and the top of the page would be
  // hidden under the header. Switch that off on <body> only while the hand plays, then put it back.
  var root = document.body;
  var oldAnchor = root.style.overflowAnchor;
  root.style.overflowAnchor = 'none';

  /** Shows one stage of the hand ('' = hidden again). */
  function set(stage) {
    box.className = 'hk-ptr' + (stage ? ' hk-ptr--' + stage : '');
  }

  set('reach');                                            // 0 ms: the hand reaches down
  setTimeout(function () { set('grab'); }, 900);           // closes into a fist
  setTimeout(function () { set('pull'); }, 1500);          // pulls the page down
  setTimeout(function () { set('done'); }, 2500);          // «تم تحديث المنتجات»
  setTimeout(function () { set(''); }, 3700);              // hidden again
  setTimeout(function () { root.style.overflowAnchor = oldAnchor; }, 4400); // after the box has closed
})();
