<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Admin – Users (GET /admin/users?q=&role=all|BUYER|SELLER, AdminController.users). READ-ONLY.
  Model: users (List<AdminUserRow>, newest first, no admins), q, role,
         countAll / countBuyers / countSellers (pills, after the search), shownCount.
  The search form is a GET form, so the search and the chosen pill stay in the URL (and after a refresh).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="adminUsers" />
<c:set var="pageTitle" value="المستخدمين | لوحة المدير | حاكورة" />
<c:set var="pillOn" value="bg-hk-green text-white" />
<c:set var="pillOff" value="border border-hk-strong bg-white text-hk-ink hover:bg-hk-soft" />
<c:set var="th" value="whitespace-nowrap px-3 py-3 text-start text-[13px] font-semibold text-hk-muted" />
<c:set var="td" value="whitespace-nowrap px-3 py-3 align-middle" />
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
    <h1 class="heading text-3xl font-semibold leading-tight text-hk-green" data-i18n="admin.users.title">المستخدمين</h1>
    <p class="mt-2 text-hk-muted" data-i18n="admin.users.sub">كل الحسابات المسجّلة، مشترين وبائعين.</p>
  </header>

  <section class="flex flex-col gap-4 rounded-[24px] bg-white p-4 shadow-card sm:p-5">
    <!-- Search (GET: stays in the URL) -->
    <form action="${ctx}/admin/users" method="get" role="search" class="flex flex-wrap items-end gap-3">
      <input type="hidden" name="role" value="${role}">
      <div class="flex min-w-0 flex-1 basis-64 flex-col gap-1.5">
        <label for="q" class="text-sm font-semibold text-hk-ink" data-i18n="admin.users.searchLabel">ابحث بالاسم أو الإيميل أو الهاتف أو اسم المتجر</label>
        <input id="q" name="q" type="search" value="<c:out value='${q}'/>" maxlength="100" class="hk-field"
               data-i18n-placeholder="admin.users.searchPh" placeholder="مثال: ليلى">
      </div>
      <button type="submit" class="hk-btn hk-btn-primary min-h-12 px-6" data-i18n="admin.search">بحث</button>
      <c:if test="${not empty q}">
        <c:url var="clearUrl" value="/admin/users"><c:param name="role" value="${role}" /></c:url>
        <a href="${clearUrl}" class="hk-btn hk-btn-secondary min-h-12 px-5" data-i18n="admin.clearSearch">مسح البحث</a>
      </c:if>
    </form>

    <!-- Role pills -->
    <div class="flex flex-wrap items-center gap-2">
      <c:url var="uAll" value="/admin/users"><c:param name="q" value="${q}" /><c:param name="role" value="all" /></c:url>
      <c:url var="uBuy" value="/admin/users"><c:param name="q" value="${q}" /><c:param name="role" value="BUYER" /></c:url>
      <c:url var="uSel" value="/admin/users"><c:param name="q" value="${q}" /><c:param name="role" value="SELLER" /></c:url>
      <a href="${uAll}" class="inline-flex min-h-10 items-center gap-1.5 rounded-full px-4 text-sm font-semibold transition ${role == 'all' ? pillOn : pillOff}" ${role == 'all' ? 'aria-current="page"' : ''}><span data-i18n="admin.pill.all">الكل</span> · ${countAll}</a>
      <a href="${uBuy}" class="inline-flex min-h-10 items-center gap-1.5 rounded-full px-4 text-sm font-semibold transition ${role == 'BUYER' ? pillOn : pillOff}" ${role == 'BUYER' ? 'aria-current="page"' : ''}><span data-i18n="admin.pill.buyers">مشترين</span> · ${countBuyers}</a>
      <a href="${uSel}" class="inline-flex min-h-10 items-center gap-1.5 rounded-full px-4 text-sm font-semibold transition ${role == 'SELLER' ? pillOn : pillOff}" ${role == 'SELLER' ? 'aria-current="page"' : ''}><span data-i18n="admin.pill.sellers">بائعين</span> · ${countSellers}</a>
      <span class="ms-auto text-sm text-hk-muted" role="status">${shownCount} <span data-i18n="admin.users.count">حساب</span></span>
    </div>

    <c:choose>
      <c:when test="${empty users}">
        <p class="py-8 text-center text-hk-muted" data-i18n="admin.users.empty">ما في مستخدمين بهذا البحث.</p>
      </c:when>
      <c:otherwise>
        <!-- Table (md and up) -->
        <div class="hidden overflow-x-auto md:block">
          <table class="w-full min-w-[920px] border-collapse text-sm">
            <caption class="sr-only" data-i18n="admin.users.title">المستخدمين</caption>
            <thead>
              <tr class="border-b border-hk-divider">
                <th scope="col" class="${th}" data-i18n="admin.col.name">الاسم</th>
                <th scope="col" class="${th}" data-i18n="admin.col.email">الإيميل</th>
                <th scope="col" class="${th}" data-i18n="admin.col.phone">الهاتف</th>
                <th scope="col" class="${th}" data-i18n="admin.col.city">المدينة</th>
                <th scope="col" class="${th}" data-i18n="admin.col.accountType">نوع الحساب</th>
                <th scope="col" class="${th}" data-i18n="admin.col.orders">الطلبات</th>
                <th scope="col" class="${th}" data-i18n="admin.col.amount">المبلغ</th>
                <th scope="col" class="${th}"><span class="sr-only" data-i18n="admin.col.action">إجراء</span></th>
              </tr>
            </thead>
            <tbody>
              <c:forEach var="u" items="${users}">
                <tr class="border-b border-hk-divider last:border-b-0">
                  <td class="${td}">
                    <span class="flex items-center gap-2.5">
                      <span class="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-hk-pale text-[13px] font-semibold text-hk-ink" aria-hidden="true"><c:out value="${u.initial}" /></span>
                      <span class="flex min-w-0 max-w-[14rem] flex-col">
                        <span class="truncate font-semibold text-hk-ink"><bdi><c:out value="${u.fullName}" /></bdi></span>
                        <c:if test="${u.seller and not empty u.storeName}"><span class="truncate text-xs text-hk-muted"><bdi><c:out value="${u.storeName}" /></bdi></span></c:if>
                      </span>
                    </span>
                  </td>
                  <td class="${td} max-w-[15rem] truncate text-hk-muted"><bdi dir="ltr"><c:out value="${u.email}" /></bdi></td>
                  <td class="${td} text-hk-muted"><c:choose><c:when test="${not empty u.phone}"><bdi dir="ltr"><c:out value="${u.phone}" /></bdi></c:when><c:otherwise>—</c:otherwise></c:choose></td>
                  <td class="${td}"><c:choose><c:when test="${not empty u.city}"><c:out value="${u.city}" /></c:when><c:otherwise>—</c:otherwise></c:choose></td>
                  <td class="${td}"><span class="hk-chip ${u.seller ? 'bg-hk-pale text-hk-green' : 'bg-hk-soft text-hk-ink'}" data-i18n="${u.seller ? 'admin.role.SELLER' : 'admin.role.BUYER'}">${u.seller ? 'بائع' : 'مشتري'}</span></td>
                  <td class="${td} font-semibold text-hk-ink">${u.orderCount}</td>
                  <td class="${td}">
                    <span class="block font-semibold text-hk-ink"><fmt:formatNumber value="${u.amount}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
                    <span class="block text-xs text-hk-muted" data-i18n="${u.seller ? 'admin.users.sales' : 'admin.users.purchases'}">${u.seller ? 'مبيعات' : 'مشتريات'}</span>
                  </td>
                  <td class="${td} text-end"><a href="${ctx}/admin/users/${u.id}" class="inline-grid min-h-10 place-items-center rounded-full border border-hk-strong px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft" data-i18n="admin.view">عرض</a></td>
                </tr>
              </c:forEach>
            </tbody>
          </table>
        </div>

        <!-- Cards (mobile) -->
        <ul class="flex flex-col gap-3 md:hidden">
          <c:forEach var="u" items="${users}">
            <li class="flex flex-col gap-3 rounded-2xl border border-hk-divider p-3.5">
              <div class="flex items-center gap-2.5">
                <span class="grid h-10 w-10 shrink-0 place-items-center rounded-full bg-hk-pale font-semibold text-hk-ink" aria-hidden="true"><c:out value="${u.initial}" /></span>
                <span class="flex min-w-0 flex-1 flex-col">
                  <span class="truncate font-semibold text-hk-ink"><bdi><c:out value="${u.fullName}" /></bdi></span>
                  <c:if test="${u.seller and not empty u.storeName}"><span class="truncate text-xs text-hk-muted"><bdi><c:out value="${u.storeName}" /></bdi></span></c:if>
                </span>
                <span class="hk-chip shrink-0 ${u.seller ? 'bg-hk-pale text-hk-green' : 'bg-hk-soft text-hk-ink'}" data-i18n="${u.seller ? 'admin.role.SELLER' : 'admin.role.BUYER'}">${u.seller ? 'بائع' : 'مشتري'}</span>
              </div>
              <dl class="grid grid-cols-[auto_minmax(0,1fr)] gap-x-3 gap-y-1 text-sm">
                <dt class="text-hk-muted" data-i18n="admin.col.email">الإيميل</dt>
                <dd class="truncate"><bdi dir="ltr"><c:out value="${u.email}" /></bdi></dd>
                <dt class="text-hk-muted" data-i18n="admin.col.phone">الهاتف</dt>
                <dd><c:choose><c:when test="${not empty u.phone}"><bdi dir="ltr"><c:out value="${u.phone}" /></bdi></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
                <dt class="text-hk-muted" data-i18n="admin.col.city">المدينة</dt>
                <dd><c:choose><c:when test="${not empty u.city}"><c:out value="${u.city}" /></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
                <dt class="text-hk-muted" data-i18n="admin.col.orders">الطلبات</dt>
                <dd class="font-semibold">${u.orderCount}</dd>
                <dt class="text-hk-muted" data-i18n="${u.seller ? 'admin.users.sales' : 'admin.users.purchases'}">${u.seller ? 'مبيعات' : 'مشتريات'}</dt>
                <dd class="font-semibold"><fmt:formatNumber value="${u.amount}" minFractionDigits="0" maxFractionDigits="2" /> ₪</dd>
              </dl>
              <a href="${ctx}/admin/users/${u.id}" class="hk-btn hk-btn-secondary hk-btn-sm" data-i18n="admin.view">عرض</a>
            </li>
          </c:forEach>
        </ul>
      </c:otherwise>
    </c:choose>
  </section>
</main>

<%@ include file="/WEB-INF/partials/admin-footer.jsp" %>
</body>
</html>
