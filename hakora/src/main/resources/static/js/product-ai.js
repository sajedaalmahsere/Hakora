/* Product page: "Ask the AI" about the seller's photo.
 * Calls GET /products/{id}/ai-review (AJAX) and shows the answer without a page refresh.
 * The AI's text is put on the page with textContent only, so it can never inject HTML.
 */

/* ---------- Page text (merged into i18n.js) ---------- */
Hakora.add({
  ar: {
    'pd.ai.title': 'رأي الذكاء الاصطناعي في الصورة',
    'pd.ai.intro': 'يفحص الذكاء الاصطناعي صورة البائع ويعطيك رأياً سريعاً. هو مجرد مساعد وقد يخطئ.',
    'pd.ai.ask': 'اسأل الذكاء الاصطناعي',
    'pd.ai.asking': 'يفحص الصورة…',
    'pd.ai.match.yes': 'الصورة تطابق المنتج المعروض',
    'pd.ai.match.no': 'الصورة قد لا تطابق المنتج المعروض',
    'pd.ai.q': 'الجودة الظاهرة',
    'pd.ai.q.good': 'جيدة',
    'pd.ai.q.fair': 'متوسطة',
    'pd.ai.q.poor': 'ضعيفة',
    'pd.ai.q.unclear': 'غير واضحة',
    'pd.ai.seen': 'ماذا تُظهر الصورة',
    'pd.ai.opinion': 'رأي الذكاء الاصطناعي',
    'pd.ai.when': 'متى أُخذت الصورة؟',
    'pd.ai.when.exif': 'التاريخ المسجّل داخل ملف الصورة: {date}',
    'pd.ai.when.none': 'لا يوجد تاريخ مسجّل داخل ملف الصورة.',
    'pd.ai.when.clues': 'ما توحي به الصورة (تقدير فقط): {text}',
    'pd.ai.concerns': 'أشياء تستحق السؤال عنها',
    'pd.ai.note': 'هذا رأي الذكاء الاصطناعي من الصورة فقط، وليس ضماناً للجودة أو لسلامة الغذاء. التاريخ المسجّل قد يكون معدّلاً أو مفقوداً.',
    'pd.ai.err.not-configured': 'خدمة الذكاء الاصطناعي غير مفعّلة بعد.',
    'pd.ai.err.no-image': 'لا توجد صورة لهذا المنتج.',
    'pd.ai.err.external-image': 'يمكن فحص الصور المرفوعة على الموقع فقط.',
    'pd.ai.err.busy': 'الخدمة مشغولة الآن. جرّب بعد دقيقة.',
    'pd.ai.err.blocked': 'لم يستطع الذكاء الاصطناعي تحليل هذه الصورة.',
    'pd.ai.err.failed': 'تعذّر فحص الصورة الآن. جرّب لاحقاً.',
    'pd.ai.err.login': 'سجّل الدخول لتستخدم هذه الميزة.',
  },
  en: {
    'pd.ai.title': 'AI opinion on this photo',
    'pd.ai.intro': 'The AI looks at the seller’s photo and gives you a quick opinion. It is only a helper and can be wrong.',
    'pd.ai.ask': 'Ask the AI',
    'pd.ai.asking': 'Checking the photo…',
    'pd.ai.match.yes': 'The photo matches the listed product',
    'pd.ai.match.no': 'The photo may not match the listed product',
    'pd.ai.q': 'Quality in the photo',
    'pd.ai.q.good': 'Good',
    'pd.ai.q.fair': 'Fair',
    'pd.ai.q.poor': 'Poor',
    'pd.ai.q.unclear': 'Unclear',
    'pd.ai.seen': 'What the photo shows',
    'pd.ai.opinion': 'AI opinion',
    'pd.ai.when': 'When was the photo taken?',
    'pd.ai.when.exif': 'Date saved inside the photo file: {date}',
    'pd.ai.when.none': 'The photo file has no saved date.',
    'pd.ai.when.clues': 'What the photo suggests (an estimate only): {text}',
    'pd.ai.concerns': 'Worth asking the seller about',
    'pd.ai.note': 'This is an AI opinion from the photo only, not a guarantee of quality or food safety. The saved date can be edited or missing.',
    'pd.ai.err.not-configured': 'The AI service is not set up yet.',
    'pd.ai.err.no-image': 'This product has no photo.',
    'pd.ai.err.external-image': 'Only photos uploaded to this site can be checked.',
    'pd.ai.err.busy': 'The service is busy right now. Try again in a minute.',
    'pd.ai.err.blocked': 'The AI could not analyse this photo.',
    'pd.ai.err.failed': 'The photo could not be checked right now. Try again later.',
    'pd.ai.err.login': 'Sign in to use this feature.',
  },
});

/* ---------- Behaviour ---------- */
(function () {
  const card = document.getElementById('aiCard');
  if (!card) return;

  const askBtn = document.getElementById('aiAsk');
  const statusEl = document.getElementById('aiStatus');
  const box = document.getElementById('aiResult');

  /** A translated text; {name} placeholders are replaced. */
  const t = (key, vars) => Object.keys(vars || {}).reduce((s, k) => s.split('{' + k + '}').join(vars[k]), Hakora.t(key));

  /** Adds <tag class="cls">text</tag> inside parent. textContent only: the AI's text can never inject HTML. */
  function add(parent, tag, cls, text) {
    const el = document.createElement(tag);
    if (cls) el.className = cls;
    if (text !== undefined) el.textContent = text;
    parent.appendChild(el);
    return el;
  }

  /** A block with a small title and a paragraph. */
  function block(title, text) {
    const div = add(box, 'div', 'flex flex-col gap-1');
    add(div, 'h3', 'text-sm font-bold text-brand-700', title);
    if (text) add(div, 'p', 'leading-relaxed', String(text));
    return div;
  }

  function dateText(iso) {
    const d = new Date(iso);
    if (isNaN(d)) return iso;
    return d.toLocaleString(Hakora.lang === 'ar' ? 'ar-u-nu-latn' : 'en-GB', { dateStyle: 'long', timeStyle: 'short' });
  }

  function render(data) {
    let r;
    try {
      r = JSON.parse(data.reviewJson);
    } catch (e) {
      fail('failed');
      return;
    }

    box.replaceChildren();

    // 1. matches the listing? + quality
    const top = add(box, 'div', 'flex flex-wrap gap-2');
    add(top, 'span', 'rounded-full px-3 py-1 text-[13px] font-semibold ' + (r.matchesListing ? 'bg-brand-200 text-brand-900' : 'bg-amber-100 text-amber-900'),
      t(r.matchesListing ? 'pd.ai.match.yes' : 'pd.ai.match.no'));
    const quality = ['good', 'fair', 'poor', 'unclear'].includes(r.quality) ? r.quality : 'unclear';
    add(top, 'span', 'rounded-full bg-brand-50 px-3 py-1 text-[13px] font-semibold', t('pd.ai.q') + ': ' + t('pd.ai.q.' + quality));

    // 2. what it sees + opinion
    block(t('pd.ai.seen'), r.summary);
    block(t('pd.ai.opinion'), r.opinion);

    // 3. when: the date saved in the file is a fact (if it exists); the AI's clues are only an estimate
    const when = block(t('pd.ai.when'));
    if (data.takenAt) {
      add(when, 'p', 'leading-relaxed', t('pd.ai.when.exif', { date: dateText(data.takenAt) }));
    } else {
      add(when, 'p', 'leading-relaxed text-brand-600/80', t('pd.ai.when.none'));
    }
    if (r.timeClues) {
      add(when, 'p', 'leading-relaxed', t('pd.ai.when.clues', { text: String(r.timeClues) }));
    }

    // 4. things to ask the seller
    if (Array.isArray(r.concerns) && r.concerns.length) {
      const div = block(t('pd.ai.concerns'));
      const list = add(div, 'ul', 'list-disc space-y-1 ps-5');
      r.concerns.forEach((c) => add(list, 'li', 'leading-relaxed', String(c)));
    }

    add(box, 'p', 'border-t border-brand-100 pt-3 text-[13px] text-brand-600/80', t('pd.ai.note'));

    statusEl.textContent = '';
    askBtn.classList.add('hidden');
    box.classList.remove('hidden');
    box.classList.add('flex');
  }

  function fail(code) {
    statusEl.textContent = t('pd.ai.err.' + code);
    askBtn.disabled = false;
  }

  async function ask() {
    askBtn.disabled = true;
    statusEl.textContent = t('pd.ai.asking');
    try {
      const res = await fetch(card.dataset.url + '?lang=' + Hakora.lang, {
        headers: { 'X-Requested-With': 'XMLHttpRequest' },
        credentials: 'same-origin',
      });
      if (res.status === 401) return fail('login');
      if (!res.ok) return fail('failed');
      const data = await res.json();
      if (data.error) return fail(data.error);
      render(data);
    } catch (e) {
      fail('failed');
    }
  }

  /** The AI's answer is in one language: when the page language changes, start again. */
  function reset() {
    box.replaceChildren();
    box.classList.add('hidden');
    box.classList.remove('flex');
    statusEl.textContent = '';
    askBtn.disabled = false;
    askBtn.classList.remove('hidden');
  }

  askBtn.addEventListener('click', ask);
  document.addEventListener('hakora:langchange', reset);
})();