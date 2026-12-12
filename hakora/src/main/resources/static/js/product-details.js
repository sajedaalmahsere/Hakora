/* Product details page: quantity box, live total, stock text and date format.
 * The server renders the whole page (WEB-INF/product-details.jsp); this script only makes the
 * quantity box work and fills the texts that contain numbers, in the current language.
 */

/* ---------- Page text (merged into i18n.js) ---------- */
Hakora.add({
  ar: {
    'pd.breadcrumb': 'مسار التنقل',
    'pd.brand': 'حاكورة',
    'pd.qty': 'الكمية',
    'pd.dec': 'إنقاص الكمية',
    'pd.inc': 'زيادة الكمية',
    'pd.add': 'أضف إلى السلة',
    'pd.unavailable': 'غير متوفر حالياً',
    'pd.ownProduct': 'ما بتقدر تشتري منتجك',
    'pd.total': 'المجموع: {total} ₪',
    'pd.limit': 'لا يمكن إضافة أكثر من {n} {unit}، وهي الكمية المتوفرة.',
    'pd.stock.ok': 'متوفر · {n} {unit} في المخزون',
    'pd.stock.low': 'متبقٍ {n} {unit} فقط',
    'pd.stock.out': 'نفدت الكمية حالياً',
    'pd.stock.untracked': 'متوفر',
    'pd.delivery': 'توصيل من البائع',
    'pd.pickup': 'استلام من البائع',
    'pd.pickupIn': 'استلام من البائع في',
    'pd.detailsTitle': 'تفاصيل المنتج',
    'pd.category': 'الفئة',
    'pd.origin': 'المنشأ',
    'pd.unit': 'وحدة البيع',
    'pd.madeOn': 'تاريخ الإنتاج',
    'pd.sellerTitle': 'البائع',
    'pd.type.farm': 'مزارع',
    'pd.type.home': 'منتج منزلي',
    'pd.sellerProducts': 'عرض منتجات البائع',
    'pd.related': 'قد يعجبك أيضاً',

    /* the product card (related products) – same words as the products page */
    'products.details': 'التفاصيل',
    'products.add': 'أضف',
    'products.unavailable': 'غير متوفر',
    'products.stock.ok': 'متوفر',
    'products.stock.low': 'كمية محدودة',
    'products.stock.out': 'غير متوفر',
  },
  en: {
    'pd.breadcrumb': 'Breadcrumb',
    'pd.brand': 'Hakoura',
    'pd.qty': 'Quantity',
    'pd.dec': 'Decrease quantity',
    'pd.inc': 'Increase quantity',
    'pd.add': 'Add to Cart',
    'pd.unavailable': 'Currently unavailable',
    'pd.ownProduct': "You can't buy your own product",
    'pd.total': 'Total: {total} ₪',
    'pd.limit': 'You can add at most {n} {unit}, the available stock.',
    'pd.stock.ok': 'In stock · {n} {unit} available',
    'pd.stock.low': 'Only {n} {unit} left',
    'pd.stock.out': 'Currently out of stock',
    'pd.stock.untracked': 'Available',
    'pd.delivery': 'Delivery by the seller',
    'pd.pickup': 'Pickup from the seller',
    'pd.pickupIn': 'Pickup from the seller in',
    'pd.detailsTitle': 'Product details',
    'pd.category': 'Category',
    'pd.origin': 'Origin',
    'pd.unit': 'Sold per',
    'pd.madeOn': 'Production date',
    'pd.sellerTitle': 'Seller',
    'pd.type.farm': 'Farmer',
    'pd.type.home': 'Home Producer',
    'pd.sellerProducts': 'View seller’s products',
    'pd.related': 'You May Also Like',

    'products.details': 'View Details',
    'products.add': 'Add',
    'products.unavailable': 'Unavailable',
    'products.stock.ok': 'Available',
    'products.stock.low': 'Limited stock',
    'products.stock.out': 'Out of stock',
  },
});

/* ---------- Behaviour ---------- */
(function () {
  const form = document.getElementById('buyForm');
  if (!form) return;

  const qty = document.getElementById('quantity');
  const dec = document.getElementById('qtyDec');
  const inc = document.getElementById('qtyInc');
  const totalEl = document.getElementById('totalText');
  const limitEl = document.getElementById('limitMsg');
  const stockEl = document.getElementById('stockText');

  const price = Number(form.dataset.price);
  const max = Number(form.dataset.max);
const unitText = () => HakoraAuto.tr(form.dataset.unit);
  const soldOut = form.dataset.soldout === 'true';

  let showLimit = false; // true right after the buyer tried to go above the stock

  /** "Total: {total}" – replaces {name} placeholders in a translated text. */
  const tf = (key, vars) => Object.keys(vars || {}).reduce((s, k) => s.split('{' + k + '}').join(vars[k]), Hakora.t(key));

  const money = (n) => (Number.isInteger(n) ? String(n) : n.toFixed(2).replace(/\.?0+$/, ''));

  /** A whole number between 1 and the stock. */
  const clamp = (n) => Math.max(1, Math.min(isNaN(n) ? 1 : n, max));

  function renderQuantity() {
    if (soldOut) {
      totalEl.textContent = '';
      limitEl.textContent = '';
      return;
    }
    const n = clamp(parseInt(qty.value, 10));
    qty.value = n;
    dec.disabled = n <= 1;
    inc.disabled = n >= max;
    totalEl.textContent = tf('pd.total', { total: money(n * price) });
     limitEl.textContent = showLimit ? tf('pd.limit', { n: max, unit: unitText() }) : '';
  }

  function setQuantity(want) {
    showLimit = want > max;
    qty.value = want;
    renderQuantity();
  }

  function renderStock() {
    if (!stockEl) return;
    const status = stockEl.dataset.stock; // ok | low | out
    const left = stockEl.dataset.left;     // empty when the seller does not track the stock
    const key = status !== 'out' && left === '' ? 'pd.stock.untracked' : 'pd.stock.' + status;
    stockEl.textContent = tf(key, { n: left, unit: HakoraAuto.tr(stockEl.dataset.unit) });
  }

  /** Writes every <time data-date> in the page language (e.g. «20 نوفمبر 2026» / «20 November 2026»). */
  function renderDates() {
    const locale = Hakora.lang === 'ar' ? 'ar-u-nu-latn' : 'en-GB';
    document.querySelectorAll('time[data-date]').forEach((el) => {
      const d = new Date(el.getAttribute('datetime') + 'T00:00:00');
      if (!isNaN(d)) {
        el.textContent = d.toLocaleDateString(locale, { day: 'numeric', month: 'long', year: 'numeric' });
      }
    });
  }

  function renderTitle() {
    document.title = document.body.dataset.productName + ' | ' + Hakora.t('pd.brand');
  }

  function refresh() {
    renderStock();
    renderQuantity();
    renderDates();
    renderTitle();
  }

  dec.addEventListener('click', () => setQuantity(clamp(parseInt(qty.value, 10)) - 1));
  inc.addEventListener('click', () => setQuantity(clamp(parseInt(qty.value, 10)) + 1));
  qty.addEventListener('change', () => setQuantity(parseInt(qty.value, 10)));

  refresh();
  document.addEventListener('hakora:langchange', refresh);
})();