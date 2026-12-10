/* Hakora – the currency list in the header (₪ / JOD / $ / €). DISPLAY ONLY.
 *
 * Home, products and the product page put today's rates on <select data-currency-select>:
 *   data-jod, data-usd, data-eur = how much 1 ₪ is worth (from ExchangeRateService on the server).
 * When the visitor picks JOD, $ or €, every price that has data-price-ils (the ₪ price) shows only
 * the chosen currency, written like the ₪ price, e.g. "2.16 JOD". Picking ₪ puts the original text back.
 * The choice is saved in the browser (localStorage), so the next page uses it too.
 *
 * Only the text on the screen changes. The cart, checkout and orders always use ₪ prices from the
 * server, and nothing here is ever sent to the server.
 * Pages without the list (cart, checkout, seller pages, or the rates are unknown) -> this does nothing.
 */
(function () {
  const STORAGE_KEY = 'hakora-currency';

  const selects = document.querySelectorAll('[data-currency-select]');
  if (selects.length === 0) {
    return;
  }

  // 1 ₪ = ? (the desktop and mobile lists carry the same numbers)
  const rates = {
    JOD: parseFloat(selects[0].dataset.jod),
    USD: parseFloat(selects[0].dataset.usd),
    EUR: parseFloat(selects[0].dataset.eur)
  };
  const symbols = { JOD: 'JOD', USD: '$', EUR: '€' };

  /** Writes every price on the page in the given currency (ILS, JOD, USD or EUR). */
  function showPrices(code) {
    const prices = document.querySelectorAll('[data-price-ils]');
    for (let i = 0; i < prices.length; i++) {
      const el = prices[i];

      // Remember the ₪ text the server wrote, the first time we see this price
      if (el.dataset.ilsText === undefined) {
        el.dataset.ilsText = el.textContent;
      }

      const ils = parseFloat(el.dataset.priceIls);
      const rate = rates[code];
      if (code === 'ILS' || isNaN(ils) || !(rate > 0)) {
        el.textContent = el.dataset.ilsText;
      } else {
        // Same look as the ₪ price ("10 ₪"): number, space, symbol, at most 2 decimals (2.16, 2.8, 3)
        const amount = Math.round(ils * rate * 100) / 100;
        el.textContent = amount + ' ' + symbols[code];
      }
    }
  }

  /** Selects the currency in both lists and updates the prices. */
  function choose(code) {
    if (code !== 'JOD' && code !== 'USD' && code !== 'EUR') {
      code = 'ILS';
    }
    for (let i = 0; i < selects.length; i++) {
      selects[i].value = code;
    }
    showPrices(code);
  }

  // The visitor's last choice (localStorage can fail in private mode -> just use ₪)
  let saved = 'ILS';
  try {
    saved = localStorage.getItem(STORAGE_KEY) || 'ILS';
  } catch (e) {
    saved = 'ILS';
  }
  choose(saved);

  for (let i = 0; i < selects.length; i++) {
    selects[i].addEventListener('change', function () {
      const code = this.value;
      choose(code);
      try {
        localStorage.setItem(STORAGE_KEY, code);
      } catch (e) {
        // not saved – the choice still works on this page
      }
    });
  }
})();
