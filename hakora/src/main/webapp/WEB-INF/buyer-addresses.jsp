<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Buyer – My addresses «عناويني» (GET /buyer/addresses, BuyerController.addresses)
  Design: "Buyer dashboard · Desktop" – addresses

  Model:
    buyer     – the signed-in User (role BUYER); its name and phone are the recipient line
    addresses – only this buyer's addresses
    buyerTab  – "addresses" (active menu item)

  Delete: POST /buyer/addresses/{id}/delete after a confirmation box.
  Orders that used the address keep their own copy, so deleting or editing never changes an old order.

  TODO (not part of this task): "default address" badge / «تعيين كافتراضي» button
  (addresses.is_default exists, but the feature is not built yet).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="عناويني | حاكورة" />
<c:set var="cardCls" value="rounded-[24px] bg-white shadow-card" />
<c:set var="headingCls" value="font-semibold text-hk-ink" />
<c:set var="btnPrimary" value="grid min-h-[52px] place-items-center rounded-full bg-hk-green px-6 text-base font-semibold text-white transition hover:bg-hk-ink" />
<c:set var="btnOutline" value="grid min-h-[42px] place-items-center rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-[1280px] flex-col gap-6 px-5 pb-16 pt-6 md:px-10 lg:flex-row lg:items-start lg:gap-8 lg:px-20 lg:pt-10">
<%@ include file="/WEB-INF/partials/buyer-menu.jsp" %>

  <main class="flex min-w-0 flex-1 flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header class="flex flex-wrap items-end justify-between gap-4">
      <div>
        <h1 class="${headingCls} text-3xl leading-tight">عناويني</h1>
        <p class="mt-1.5 text-hk-muted">العناوين التي تختار منها عند إتمام الطلب.</p>
      </div>
      <a href="${ctx}/buyer/addresses/new" class="${btnPrimary}">إضافة عنوان</a>
    </header>

    <c:choose>
      <%-- ===================== Empty state ===================== --%>
      <c:when test="${empty addresses}">
        <div class="${cardCls} flex flex-col items-center gap-3 px-6 py-12 text-center">
          <span class="grid h-14 w-14 place-items-center rounded-full bg-hk-soft text-hk-green" aria-hidden="true">
            <svg class="h-7 w-7" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M12 21s-7-6.2-7-11.5A7 7 0 0 1 19 9.5C19 14.8 12 21 12 21Z"/><circle cx="12" cy="9.5" r="2.5"/></svg>
          </span>
          <p class="font-semibold">لا توجد عناوين محفوظة بعد.</p>
          <p class="max-w-sm text-sm text-hk-muted">أضف عنواناً لتستخدمه عند الطلب.</p>
          <a href="${ctx}/buyer/addresses/new" class="${btnOutline}">إضافة عنوان</a>
        </div>
      </c:when>

      <%-- ===================== Address cards ===================== --%>
      <c:otherwise>
        <ul class="grid gap-4 md:grid-cols-2">
          <c:forEach var="a" items="${addresses}">
            <li class="${cardCls} flex flex-col gap-4 p-5">
              <address class="flex flex-col gap-1 not-italic">
                <span class="text-lg font-semibold"><c:out value="${a.city}" /></span>
                <span><c:out value="${a.street}" /></span>
                <span class="text-hk-muted"><c:out value="${a.details}" /></span>
                <span class="mt-1 text-sm text-hk-muted">المستلم: <c:out value="${buyer.fullName}" /> · <span dir="ltr"><c:out value="${buyer.phone}" /></span></span>
              </address>

              <%-- Delete confirmation without JavaScript: «حذف» opens the box, «إلغاء» closes it.
                   While the box is open, «تعديل» is hidden so the question gets the full width. --%>
              <div class="mt-auto flex gap-2">
                <a href="${ctx}/buyer/addresses/${a.id}/edit" class="${btnOutline} flex-1 [div:has(details[open])>&]:hidden">تعديل</a>
                <details class="group flex-1">
                <summary class="grid min-h-[42px] cursor-pointer list-none place-items-center rounded-full border border-hk-danger bg-white px-4 text-sm font-semibold text-hk-danger transition hover:bg-hk-danger/5 group-open:hidden [&::-webkit-details-marker]:hidden">حذف</summary>
                <div role="alertdialog" aria-labelledby="del${a.id}" class="flex flex-col gap-3 rounded-xl border border-hk-danger/30 bg-hk-danger/5 p-4">
                  <p id="del${a.id}" class="font-semibold text-hk-danger">هل تريد حذف هذا العنوان؟</p>
                  <div class="flex gap-2">
                    <form action="${ctx}/buyer/addresses/${a.id}/delete" method="post" class="flex-1">
                      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                      <button type="submit" class="min-h-[42px] w-full rounded-full bg-hk-danger px-4 text-sm font-semibold text-white transition hover:bg-hk-danger/90">نعم، احذف</button>
                    </form>
                    <a href="${ctx}/buyer/addresses" onclick="this.closest('details').open = false; return false;" class="${btnOutline} flex-1">إلغاء</a>
                  </div>
                </div>
                </details>
              </div>
            </li>
          </c:forEach>
        </ul>
      </c:otherwise>
    </c:choose>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
