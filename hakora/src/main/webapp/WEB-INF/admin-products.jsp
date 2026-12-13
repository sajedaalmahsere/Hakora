<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Admin – Products (GET /admin/products?q=&state=all|onshow|soon|waiting|archived&stock=all|available|unavailable
  &category=&store=&sort=newest|ending|price|store&page=, AdminController.products). READ-ONLY.
  Model: products (List<AdminProductRow>: only the rows of this page, filtered and sorted on the server),
         pageInfo (AdminPageInfo), pagerBase (URL with the filters, for the pager),
         boxes (Map state -> count for the whole site: the 4 boxes on top),
         counts (Map state -> count with the other filters: the state pills),
         categories / stores (Map id -> name, for the selects),
         q, state, stock, category, store, sort (the chosen values; wrong URL values already fell back).
  GET form: every filter stays in the URL (and after a refresh).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="adminProducts" />
<c:set var="pageTitle" value="المنتجات المعروضة | لوحة المدير | حاكورة" />
<c:set var="pillOn" value="bg-hk-green text-white" />
<c:set var="pillOff" value="border border-hk-strong bg-white text-hk-ink hover:bg-hk-soft" />
<c:set var="label" value="text-sm font-semibold text-hk-ink" />
<c:set var="th" value="whitespace-nowrap px-3 py-3 text-start text-[13px] font-semibold text-hk-muted" />
<c:set var="td" value="whitespace-nowrap px-3 py-3 align-middle" />
<c:set var="box" value="flex flex-col gap-1 rounded-2xl p-3.5 transition hover:-translate-y-0.5 sm:p-4" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/admin-i18n.js" defer></script>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-10 pt-6 lg:px-10 lg:pt-10">

  <header>
    <h1 class="heading text-3xl font-semibold leading-tight text-hk-green" data-i18n="admin.products.title">المنتجات المعروضة</h1>
    <p class="mt-2 text-hk-muted" data-i18n="admin.products.sub">كل المنتجات في حاكورة ومدة عرضها.</p>
    <p class="mt-1 text-sm text-hk-muted" data-i18n="admin.products.check">يفحص الموقع المنتجات كل 10 دقائق.</p>
  </header>

  <!-- The 4 boxes: the whole site (click = that state) -->
  <div class="grid grid-cols-2 gap-3 sm:gap-5 lg:grid-cols-4">
    <a href="${ctx}/admin/products?state=onshow" class="${box} bg-hk-pale ${state == 'onshow' ? 'ring-2 ring-hk-green' : ''}">
      <span class="text-sm font-medium text-hk-ink" data-i18n="admin.life.onShow">معروضة الآن</span>
      <span class="text-2xl font-semibold text-hk-green">${boxes['onshow']}</span>
    </a>
    <a href="${ctx}/admin/products?state=soon" class="${box} bg-hk-honey/30 ${state == 'soon' ? 'ring-2 ring-hk-amber' : ''}">
      <span class="text-sm font-medium text-hk-ink" data-i18n="admin.life.soon">تنتهي خلال 6 ساعات</span>
      <span class="text-2xl font-semibold text-hk-amber">${boxes['soon']}</span>
    </a>
    <a href="${ctx}/admin/products?state=waiting" class="${box} bg-hk-pink ${state == 'waiting' ? 'ring-2 ring-hk-danger' : ''}">
      <span class="text-sm font-medium text-hk-ink" data-i18n="admin.life.waiting">انتهت · بانتظار الحذف</span>
      <span class="text-2xl font-semibold text-hk-danger">${boxes['waiting']}</span>
    </a>
    <a href="${ctx}/admin/products?state=archived" class="${box} bg-hk-lav ${state == 'archived' ? 'ring-2 ring-[#4A3D7A]' : ''}">
      <span class="text-sm font-medium text-hk-ink" data-i18n="admin.life.archived">مؤرشفة</span>
      <span class="text-2xl font-semibold text-[#4A3D7A]">${boxes['archived']}</span>
    </a>
  </div>

  <section class="flex flex-col gap-4 rounded-[24px] bg-white p-4 shadow-card sm:p-5">
    <!-- Search, stock, category, store, sort (GET: stays in the URL) -->
    <form action="${ctx}/admin/products" method="get" role="search" class="grid gap-3 sm:grid-cols-2 lg:grid-cols-6 lg:items-end">
      <input type="hidden" name="state" value="${state}">
      <div class="flex min-w-0 flex-col gap-1.5 sm:col-span-2">
        <label for="q" class="${label}" data-i18n="admin.products.searchLabel">ابحث باسم المنتج أو المتجر</label>
        <input id="q" name="q" type="search" value="<c:out value='${q}'/>" maxlength="100" class="hk-field"
               data-i18n-placeholder="admin.products.searchPh" placeholder="مثال: بندورة">
      </div>
      <div class="flex min-w-0 flex-col gap-1.5">
        <label for="stock" class="${label}" data-i18n="admin.col.availability">التوفر</label>
        <select id="stock" name="stock" class="hk-field cursor-pointer">
          <option value="all" ${stock == 'all' ? 'selected' : ''} data-i18n="admin.pill.all">الكل</option>
          <option value="available" ${stock == 'available' ? 'selected' : ''} data-i18n="admin.prod.available">متوفر</option>
          <option value="unavailable" ${stock == 'unavailable' ? 'selected' : ''} data-i18n="admin.prod.notAvailable">غير متوفر</option>
        </select>
      </div>
      <div class="flex min-w-0 flex-col gap-1.5">
        <label for="category" class="${label}" data-i18n="admin.col.category">الفئة</label>
        <select id="category" name="category" class="hk-field cursor-pointer">
          <option value="" data-i18n="admin.filter.allCategories">كل الفئات</option>
          <c:forEach var="cat" items="${categories}">
            <option value="${cat.key}" ${cat.key == category ? 'selected' : ''}><c:out value="${cat.value}" /></option>
          </c:forEach>
        </select>
      </div>
      <div class="flex min-w-0 flex-col gap-1.5">
        <label for="store" class="${label}" data-i18n="admin.col.store">المتجر</label>
        <select id="store" name="store" class="hk-field cursor-pointer">
          <option value="" data-i18n="admin.filter.allStores">كل المتاجر</option>
          <c:forEach var="st" items="${stores}">
            <option value="${st.key}" ${st.key == store ? 'selected' : ''}><c:out value="${st.value}" /></option>
          </c:forEach>
        </select>
      </div>
      <div class="flex min-w-0 flex-col gap-1.5">
        <label for="sort" class="${label}" data-i18n="admin.sellers.sort">الترتيب</label>
        <select id="sort" name="sort" class="hk-field cursor-pointer">
          <option value="newest" ${sort == 'newest' ? 'selected' : ''} data-i18n="admin.sort.newest">الأحدث</option>
          <option value="ending" ${sort == 'ending' ? 'selected' : ''} data-i18n="admin.sort.ending">الأقرب للانتهاء</option>
          <option value="price" ${sort == 'price' ? 'selected' : ''} data-i18n="admin.sort.price">السعر</option>
          <option value="store" ${sort == 'store' ? 'selected' : ''} data-i18n="admin.sort.store">المتجر</option>
        </select>
      </div>
      <button type="submit" class="hk-btn hk-btn-primary min-h-12 px-6 sm:col-span-2 lg:col-span-6 lg:w-fit lg:justify-self-end" data-i18n="admin.apply">عرض</button>
    </form>

    <!-- State pills (keep the other filters); the numbers follow the other filters -->
    <div class="flex flex-wrap items-center gap-2">
      <c:forEach var="pill" items="all,onshow,soon,waiting,archived">
        <c:url var="pillUrl" value="/admin/products"><c:param name="q" value="${q}" /><c:param name="stock" value="${stock}" /><c:param name="category" value="${category}" /><c:param name="store" value="${store}" /><c:param name="sort" value="${sort}" /><c:param name="state" value="${pill}" /></c:url>
        <a href="${pillUrl}" class="inline-flex min-h-10 items-center gap-1.5 rounded-full px-4 text-sm font-semibold transition ${state == pill ? pillOn : pillOff}" ${state == pill ? 'aria-current="page"' : ''}>
          <c:choose>
            <c:when test="${pill == 'all'}"><span data-i18n="admin.pill.all">الكل</span></c:when>
            <c:when test="${pill == 'onshow'}"><span data-i18n="admin.state.onshow">معروضة</span></c:when>
            <c:when test="${pill == 'soon'}"><span data-i18n="admin.state.soon">تنتهي قريباً</span></c:when>
            <c:when test="${pill == 'waiting'}"><span data-i18n="admin.state.waiting">بانتظار الحذف</span></c:when>
            <c:otherwise><span data-i18n="admin.state.archived">مؤرشفة</span></c:otherwise>
          </c:choose>
          · ${counts[pill]}</a>
      </c:forEach>
    </div>
  </section>

  <c:choose>
    <c:when test="${empty products}">
      <p class="rounded-[24px] bg-white p-8 text-center text-hk-muted shadow-card" data-i18n="admin.products.empty">ما في منتجات بهالاختيار.</p>
    </c:when>
    <c:otherwise>
      <section class="flex flex-col gap-4 rounded-[24px] bg-white p-4 shadow-card sm:p-5">

        <%-- Desktop / tablet: table (scrolls sideways when too wide) --%>
        <div class="hidden overflow-x-auto md:block">
          <table class="w-full min-w-[1040px] border-collapse text-sm">
            <caption class="sr-only" data-i18n="admin.products.title">المنتجات المعروضة</caption>
            <thead>
              <tr class="border-b border-hk-divider">
                <th scope="col" class="${th}"><span class="sr-only" data-i18n="admin.col.image">الصورة</span></th>
                <th scope="col" class="${th}" data-i18n="admin.col.product">المنتج</th>
                <th scope="col" class="${th}" data-i18n="admin.col.store">المتجر</th>
                <th scope="col" class="${th}" data-i18n="admin.col.category">الفئة</th>
                <th scope="col" class="${th}" data-i18n="admin.col.price">السعر</th>
                <th scope="col" class="${th}" data-i18n="admin.col.quantity">الكمية</th>
                <th scope="col" class="${th}" data-i18n="admin.col.productionDate">تاريخ الإنتاج</th>
                <th scope="col" class="${th}" data-i18n="admin.col.availability">التوفر</th>
                <th scope="col" class="${th}" data-i18n="admin.col.lifetime">مدة العرض</th>
                <th scope="col" class="${th}"><span class="sr-only" data-i18n="admin.col.productPage">صفحة المنتج</span></th>
              </tr>
            </thead>
            <tbody>
              <c:forEach var="p" items="${products}">
                <tr class="border-b border-hk-divider last:border-b-0 ${p.lifeState == 'archived' ? 'opacity-60' : ''}">
                  <td class="${td} w-14">
                    <c:choose>
                      <c:when test="${not empty p.imageUrl}"><img src="<c:out value='${p.imageUrl}'/>" alt="" loading="lazy" onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'" class="h-10 w-10 rounded-xl object-cover"></c:when>
                      <c:otherwise><span class="grid h-10 w-10 place-items-center rounded-xl bg-hk-pale font-semibold text-hk-ink" aria-hidden="true"><c:out value="${p.initial}" /></span></c:otherwise>
                    </c:choose>
                  </td>
                  <td class="${td} max-w-[14rem] truncate font-semibold text-hk-ink"><bdi><c:out value="${p.name}" /></bdi></td>
                  <td class="${td} max-w-[12rem] truncate">
                    <c:choose>
                      <c:when test="${not empty p.storeId}"><a href="${ctx}/admin/sellers/${p.storeId}" class="font-medium text-hk-ink underline-offset-4 hover:text-hk-green hover:underline"><bdi><c:out value="${p.storeName}" /></bdi></a></c:when>
                      <c:otherwise>—</c:otherwise>
                    </c:choose>
                  </td>
                  <td class="${td}"><c:choose><c:when test="${not empty p.categoryName}"><c:out value="${p.categoryName}" /></c:when><c:otherwise>—</c:otherwise></c:choose></td>
                  <td class="${td}"><span><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty p.unit}"> / <c:out value="${p.unit}" /></c:if></span></td>
                  <td class="${td}"><c:choose><c:when test="${p.quantity != null}">${p.quantity}</c:when><c:otherwise>—</c:otherwise></c:choose></td>
                  <td class="${td} text-hk-muted"><c:choose><c:when test="${not empty p.productionDateAr}"><span class="hk-ar" data-no-tr><c:out value="${p.productionDateAr}" /></span><span class="hk-en" data-no-tr><c:out value="${p.productionDateEn}" /></span></c:when><c:otherwise>—</c:otherwise></c:choose></td>
                  <td class="${td}"><span class="hk-chip ${p.available ? 'bg-hk-pale text-hk-green' : 'bg-hk-soft text-hk-muted'}" data-i18n="${p.available ? 'admin.prod.available' : 'admin.prod.notAvailable'}">${p.available ? 'متوفر' : 'غير متوفر'}</span></td>
                  <td class="${td}">
                    <c:choose>
                      <c:when test="${p.lifeState == 'soon'}"><span class="hk-chip bg-hk-honey/40 text-hk-amber"><c:out value="${p.hoursText}" /></span></c:when>
                      <c:when test="${p.lifeState == 'show'}"><span class="hk-chip bg-hk-pale text-hk-green"><c:out value="${p.hoursText}" /></span></c:when>
                      <c:when test="${p.lifeState == 'waiting'}"><span class="hk-chip bg-hk-pink text-hk-danger" data-i18n="admin.life.chipWaiting">انتهى · بانتظار الحذف</span></c:when>
                      <c:when test="${p.lifeState == 'archived'}"><span class="hk-chip bg-hk-lav text-[#4A3D7A]" data-i18n="admin.life.chipArchived">مؤرشف · في طلب</span></c:when>
                      <c:otherwise><span class="hk-chip bg-hk-soft text-hk-muted" data-i18n="admin.life.chipOld">بدون مدة (منتج قديم)</span></c:otherwise>
                    </c:choose>
                  </td>
                  <td class="${td}">
                    <c:if test="${p.lifeState == 'show' or p.lifeState == 'soon' or p.lifeState == 'old'}">
                      <a href="${ctx}/products/${p.id}" class="inline-flex min-h-9 items-center rounded-full border border-hk-strong px-3.5 text-[13px] font-semibold text-hk-ink transition hover:bg-hk-soft"><span data-i18n="admin.view">عرض</span><span class="sr-only">: <c:out value="${p.name}" /></span></a>
                    </c:if>
                  </td>
                </tr>
              </c:forEach>
            </tbody>
          </table>
        </div>

        <%-- Mobile: one card per product --%>
        <ul class="flex flex-col gap-3 md:hidden">
          <c:forEach var="p" items="${products}">
            <li class="flex flex-col gap-3 rounded-2xl border border-hk-divider p-3.5 ${p.lifeState == 'archived' ? 'opacity-60' : ''}">
              <div class="flex items-start gap-3">
                <c:choose>
                  <c:when test="${not empty p.imageUrl}"><img src="<c:out value='${p.imageUrl}'/>" alt="" loading="lazy" onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'" class="h-14 w-14 shrink-0 rounded-xl object-cover"></c:when>
                  <c:otherwise><span class="grid h-14 w-14 shrink-0 place-items-center rounded-xl bg-hk-pale text-lg font-semibold text-hk-ink" aria-hidden="true"><c:out value="${p.initial}" /></span></c:otherwise>
                </c:choose>
                <div class="flex min-w-0 flex-1 flex-col gap-0.5">
                  <span class="truncate font-semibold text-hk-ink"><bdi><c:out value="${p.name}" /></bdi></span>
                  <c:if test="${not empty p.storeId}"><a href="${ctx}/admin/sellers/${p.storeId}" class="truncate text-[13px] text-hk-ink underline underline-offset-4"><bdi><c:out value="${p.storeName}" /></bdi></a></c:if>
                  <span class="text-sm font-semibold text-hk-green"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty p.unit}"> / <c:out value="${p.unit}" /></c:if></span>
                </div>
              </div>
              <p class="flex flex-wrap gap-2">
                <span class="hk-chip ${p.available ? 'bg-hk-pale text-hk-green' : 'bg-hk-soft text-hk-muted'}" data-i18n="${p.available ? 'admin.prod.available' : 'admin.prod.notAvailable'}">${p.available ? 'متوفر' : 'غير متوفر'}</span>
                <c:choose>
                  <c:when test="${p.lifeState == 'soon'}"><span class="hk-chip bg-hk-honey/40 text-hk-amber"><c:out value="${p.hoursText}" /></span></c:when>
                  <c:when test="${p.lifeState == 'show'}"><span class="hk-chip bg-hk-pale text-hk-green"><c:out value="${p.hoursText}" /></span></c:when>
                  <c:when test="${p.lifeState == 'waiting'}"><span class="hk-chip bg-hk-pink text-hk-danger" data-i18n="admin.life.chipWaiting">انتهى · بانتظار الحذف</span></c:when>
                  <c:when test="${p.lifeState == 'archived'}"><span class="hk-chip bg-hk-lav text-[#4A3D7A]" data-i18n="admin.life.chipArchived">مؤرشف · في طلب</span></c:when>
                  <c:otherwise><span class="hk-chip bg-hk-soft text-hk-muted" data-i18n="admin.life.chipOld">بدون مدة (منتج قديم)</span></c:otherwise>
                </c:choose>
              </p>
              <dl class="grid grid-cols-[auto_minmax(0,1fr)] gap-x-3 gap-y-1 text-sm">
                <dt class="text-hk-muted" data-i18n="admin.col.category">الفئة</dt>
                <dd class="truncate"><c:choose><c:when test="${not empty p.categoryName}"><c:out value="${p.categoryName}" /></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
                <dt class="text-hk-muted" data-i18n="admin.col.quantity">الكمية</dt>
                <dd><c:choose><c:when test="${p.quantity != null}">${p.quantity}</c:when><c:otherwise>—</c:otherwise></c:choose></dd>
                <dt class="text-hk-muted" data-i18n="admin.col.productionDate">تاريخ الإنتاج</dt>
                <dd><c:choose><c:when test="${not empty p.productionDateAr}"><span class="hk-ar" data-no-tr><c:out value="${p.productionDateAr}" /></span><span class="hk-en" data-no-tr><c:out value="${p.productionDateEn}" /></span></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
              </dl>
              <c:if test="${p.lifeState == 'show' or p.lifeState == 'soon' or p.lifeState == 'old'}">
                <a href="${ctx}/products/${p.id}" class="hk-btn hk-btn-secondary hk-btn-sm"><span data-i18n="admin.products.viewPublic">عرض صفحة المنتج</span><span class="sr-only">: <c:out value="${p.name}" /></span></a>
              </c:if>
            </li>
          </c:forEach>
        </ul>

        <c:url var="pagerBase" value="/admin/products"><c:param name="q" value="${q}" /><c:param name="state" value="${state}" /><c:param name="stock" value="${stock}" /><c:param name="category" value="${category}" /><c:param name="store" value="${store}" /><c:param name="sort" value="${sort}" /></c:url>
        <%@ include file="/WEB-INF/partials/admin-pager.jsp" %>
      </section>
    </c:otherwise>
  </c:choose>
</main>

<%@ include file="/WEB-INF/partials/admin-footer.jsp" %>
</body>
</html>
