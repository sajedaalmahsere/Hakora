/* Products page: search, category / price / city / stock filters and sorting – all in the browser.
 * The server renders every product card (WEB-INF/tags/product-card.tag) with data-* attributes;
 * this script only shows, hides and re-orders them.
 */

/* ---------- Page text (merged into i18n.js) ---------- */
Hakora.add({
  ar: {
    'products.pageTitle': 'المنتجات | حاكورة',
    'products.breadcrumb': 'مسار التنقل',
    'products.title': 'اكتشف المنتجات المحلية',
    'products.subtitle': 'تصفّح منتجات زراعية طازجة وأكلاً بيتياً أصيلاً من منتجين فلسطينيين محليين.',
    'products.searchLabel': 'ابحث عن منتج',
    'products.searchPh': 'ابحث عن منتجات…',
    'products.clearSearch': 'مسح البحث',
    'products.all': 'كل المنتجات',
    'products.filters': 'الفلاتر',
    'products.showFilters': 'الفلاتر والترتيب',
    'products.hideFilters': 'إخفاء الفلاتر',
    'products.reset': 'إعادة ضبط',
    'products.resetAll': 'إعادة ضبط كل الفلاتر',
    'products.category': 'الفئة',
    'products.price': 'السعر (₪)',
    'products.min': 'من',
    'products.max': 'إلى',
    'products.priceError': 'الحد الأدنى أكبر من الحد الأعلى.',
    'products.city': 'المدينة',
    'products.allCities': 'كل المدن',
    'products.availability': 'التوفّر',
    'products.inStock': 'المتوفر فقط',
    'products.sortBy': 'ترتيب حسب',
    'products.sortNew': 'الأحدث',
    'products.sortAsc': 'السعر: من الأقل للأعلى',
    'products.sortDesc': 'السعر: من الأعلى للأقل',
    'products.count': 'عرض {n} منتجات',
    'products.showN': 'عرض {n} منتجات',
    'products.details': 'عرض التفاصيل',
    'products.add': 'أضف',
    'products.unavailable': 'غير متوفر',
    'products.stock.ok': 'متوفر',
    'products.stock.low': 'كمية محدودة',
    'products.stock.out': 'غير متوفر',
    'products.emptyQ': 'لا توجد نتائج لـ «{q}»',
    'products.emptyQText': 'تأكد من الكتابة، أو جرّب كلمة أخرى مثل «زيت» أو «مكدوس».',
    'products.emptyF': 'لا توجد منتجات تطابق الفلاتر',
    'products.emptyFText': 'جرّب توسيع نطاق السعر، أو اختر مدينة أخرى، أو أعد ضبط الفلاتر.',
    'products.none': 'لا توجد منتجات بعد',
    'products.noneText': 'لم يُضف البائعون أي منتجات حتى الآن. عُد قريباً!',
  },
  en: {
    'products.pageTitle': 'Products | Hakoura',
    'products.breadcrumb': 'Breadcrumb',
    'products.title': 'Discover Local Products',
    'products.subtitle': 'Explore fresh agricultural products and authentic homemade food from local Palestinian producers.',
    'products.searchLabel': 'Search products',
    'products.searchPh': 'Search for products...',
    'products.clearSearch': 'Clear search',
    'products.all': 'All Products',
    'products.filters': 'Filters',
    'products.showFilters': 'Filters',
    'products.hideFilters': 'Hide filters',
    'products.reset': 'Reset',
    'products.resetAll': 'Reset all filters',
    'products.category': 'Category',
    'products.price': 'Price (₪)',
    'products.min': 'Min',
    'products.max': 'Max',
    'products.priceError': 'Min price is higher than max price.',
    'products.city': 'City',
    'products.allCities': 'All cities',
    'products.availability': 'Availability',
    'products.inStock': 'In stock only',
    'products.sortBy': 'Sort by',
    'products.sortNew': 'Newest',
    'products.sortAsc': 'Price: Low to High',
    'products.sortDesc': 'Price: High to Low',
    'products.count': 'Showing {n} products',
    'products.showN': 'Show {n} products',
    'products.details': 'View Details',
    'products.add': 'Add',
    'products.unavailable': 'Unavailable',
    'products.stock.ok': 'Available',
    'products.stock.low': 'Limited stock',
    'products.stock.out': 'Out of stock',
    'products.emptyQ': 'No results for “{q}”',
    'products.emptyQText': 'Check the spelling, or try another word like “oil” or “makdous”.',
    'products.emptyF': 'No products match these filters',
    'products.emptyFText': 'Try a wider price range, another city, or reset the filters.',
    'products.none': 'No products yet',
    'products.noneText': 'Sellers haven’t added any products yet. Check back soon!',
  },
});

document.addEventListener('DOMContentLoaded', () => {
  const $  = (id) => document.getElementById(id);
  const $$ = (sel) => [...document.querySelectorAll(sel)];
  const tf = (key, vars = {}) => Object.keys(vars).reduce((s, k) => s.replace('{' + k + '}', vars[k]), Hakora.t(key));

  const grid        = $('productGrid');
  const cards       = $$('[data-product]');
  const searchForm  = $('searchForm');
  const q           = $('q');
  const clearBtn    = $('clearSearch');
  const chips       = $$('[data-chip]');
  const radios      = $$('input[name="category"]');
  const minPrice    = $('minPrice');
  const maxPrice    = $('maxPrice');
  const priceError  = $('priceError');
  const city        = $('city');
  const inStock     = $('inStock');
  const sort        = $('sort');
  const filters     = $('filters');
  const toggleBtn   = $('filtersToggle');
  const toggleText  = $('filtersToggleText');
  const activeBadge = $('activeFilters');
  const showResults = $('showResults');
  const resultCount = $('resultCount');
  const emptyState  = $('emptyState');
  const emptyTitle  = $('emptyTitle');
  const emptyText   = $('emptyText');
  const emptyClear  = $('emptyClearSearch');

  const CHIP_ON  = ['border-brand-700', 'bg-brand-700', 'text-white'];
  const CHIP_OFF = ['border-brand-200', 'bg-white', 'text-brand-900'];

  /* ---------- Read each card once ---------- */
  const items = cards.map((el) => ({
    el,
    id: Number(el.dataset.id) || 0,
    category: el.dataset.category || '',
    price: Number(el.dataset.price) || 0,
    city: el.dataset.city || '',
    stock: el.dataset.stock || 'ok',
    text: [el.querySelector('[data-name]'), el.querySelector('[data-desc]'), el.querySelector('[data-seller]')]
      .map((n) => (n ? n.textContent : '')).join(' ').toLowerCase(),
  }));

  /* ---------- City list comes from the products themselves ---------- */
  [...new Set(items.map((i) => i.city).filter(Boolean))]
    .sort((a, b) => a.localeCompare(b, 'ar'))
    .forEach((name) => city.add(new Option(name, name)));

  /* ---------- State (starts from the URL: ?q= &category= &sort=) ---------- */
  const params = new URLSearchParams(location.search);
  const state = {
    q: params.get('q') || '',
    category: params.get('category') || 'all',
    sort: ['new', 'asc', 'desc'].includes(params.get('sort')) ? params.get('sort') : 'new',
  };
  if (!chips.some((c) => c.dataset.chip === state.category)) state.category = 'all';
  q.value = state.q;
  sort.value = state.sort;

  /* ---------- Main render ---------- */
  function num(input) {
    return input.value === '' ? null : Number(input.value);
  }

  function render() {
    const query = q.value.trim().toLowerCase();
    const min = num(minPrice);
    const max = num(maxPrice);
    const badPrice = min != null && max != null && min > max;

    priceError.classList.toggle('hidden', !badPrice);
    clearBtn.classList.toggle('hidden', !query);
    clearBtn.classList.toggle('grid', !!query);

    // 1) every filter except category -> gives the counts on the chips
    const base = items.filter((i) =>
      (!query || i.text.includes(query)) &&
      (city.value === 'all' || i.city === city.value) &&
      (badPrice || min == null || i.price >= min) &&
      (badPrice || max == null || i.price <= max) &&
      (!inStock.checked || i.stock !== 'out'));

    const counts = { all: base.length };
    base.forEach((i) => { counts[i.category] = (counts[i.category] || 0) + 1; });
    $$('[data-count]').forEach((el) => { el.textContent = counts[el.dataset.count] || 0; });

    // 2) category
    const shown = base.filter((i) => state.category === 'all' || i.category === state.category);

    // 3) sort (re-append in order) and show / hide
    const sorted = shown.slice().sort((a, b) =>
      state.sort === 'asc' ? a.price - b.price : state.sort === 'desc' ? b.price - a.price : b.id - a.id);
    const visible = new Set(sorted);
    // (a class, not the hidden attribute: the card's "flex" class would override [hidden])
    items.forEach((i) => i.el.classList.toggle('hidden', !visible.has(i)));
    sorted.forEach((i) => grid.appendChild(i.el));

    // chips + radios
    chips.forEach((c) => {
      const on = c.dataset.chip === state.category;
      c.setAttribute('aria-pressed', String(on));
      c.classList.remove(...(on ? CHIP_OFF : CHIP_ON));
      c.classList.add(...(on ? CHIP_ON : CHIP_OFF));
    });
    radios.forEach((r) => { r.checked = r.value === state.category; });

    // texts
    const n = sorted.length;
    resultCount.textContent = tf('products.count', { n });
    showResults.textContent = tf('products.showN', { n });

    const active = (state.category !== 'all') + (city.value !== 'all') + (min != null || max != null) + inStock.checked;
    activeBadge.textContent = active;
    activeBadge.classList.toggle('hidden', !active);

    // empty state
    const empty = n === 0;
    grid.classList.toggle('hidden', empty);
    emptyState.classList.toggle('hidden', !empty);
    emptyState.classList.toggle('flex', empty);
    if (empty) {
      const key = items.length === 0 ? 'none' : query ? 'emptyQ' : 'emptyF';
      emptyTitle.textContent = tf('products.' + key, { q: q.value.trim() });
      emptyText.textContent = Hakora.t('products.' + key + 'Text');
      emptyClear.classList.toggle('hidden', !query);
      emptyState.querySelector('[data-reset]').classList.toggle('hidden', items.length === 0);
    }

    syncUrl();
  }

  /* Keep ?q= &category= &sort= in the address bar, so the page can be shared or refreshed. */
  function syncUrl() {
    const p = new URLSearchParams();
    if (q.value.trim()) p.set('q', q.value.trim());
    if (state.category !== 'all') p.set('category', state.category);
    if (state.sort !== 'new') p.set('sort', state.sort);
    const qs = p.toString();
    history.replaceState(null, '', location.pathname + (qs ? '?' + qs : '') + location.hash);
  }

  function setCategory(id) {
    state.category = id;
    render();
  }

  function resetAll() {
    q.value = '';
    minPrice.value = '';
    maxPrice.value = '';
    city.value = 'all';
    inStock.checked = false;
    state.category = 'all';
    state.sort = 'new';
    sort.value = 'new';
    render();
  }

  function setFiltersOpen(open) {
    toggleBtn.setAttribute('aria-expanded', String(open));
    filters.classList.toggle('hidden', !open);
    toggleText.dataset.i18n = open ? 'products.hideFilters' : 'products.showFilters';
    toggleText.textContent = Hakora.t(toggleText.dataset.i18n);
  }

  /* ---------- Events ---------- */
  searchForm.addEventListener('submit', (e) => { e.preventDefault(); render(); });
  q.addEventListener('input', render);
  clearBtn.addEventListener('click', () => { q.value = ''; render(); q.focus(); });
  emptyClear.addEventListener('click', () => { q.value = ''; render(); q.focus(); });

  chips.forEach((c) => c.addEventListener('click', () => setCategory(c.dataset.chip)));
  radios.forEach((r) => r.addEventListener('change', () => setCategory(r.value)));

  [minPrice, maxPrice].forEach((el) => el.addEventListener('input', render));
  city.addEventListener('change', render);
  inStock.addEventListener('change', render);
  sort.addEventListener('change', () => { state.sort = sort.value; render(); });
  $$('[data-reset]').forEach((b) => b.addEventListener('click', resetAll));

  toggleBtn.addEventListener('click', () => setFiltersOpen(toggleBtn.getAttribute('aria-expanded') !== 'true'));
  showResults.addEventListener('click', () => {
    setFiltersOpen(false);
    grid.scrollIntoView({ behavior: 'smooth', block: 'start' });
  });

  // Texts with numbers are built here, so rebuild them when the language changes.
  document.addEventListener('hakora:langchange', render);

  render();

  // On mobile the chips scroll sideways: make sure the selected one is visible.
  const selectedChip = chips.find((c) => c.dataset.chip === state.category);
  if (selectedChip && state.category !== 'all') selectedChip.scrollIntoView({ block: 'nearest', inline: 'center' });
});
