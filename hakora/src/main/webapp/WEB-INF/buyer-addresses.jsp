<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Buyer – My addresses (GET /buyer/addresses, BuyerController.addresses)
  Model: buyer, addresses (only this buyer's)
  Delete: POST /buyer/addresses/{id}/delete after a confirmation step
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="عناويني | حاكورة" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
<%@ include file="/WEB-INF/partials/design-fonts.jsp" %>
</head>
<body class="min-h-screen bg-white font-sans text-brand-900 antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:flex-row lg:items-start lg:gap-8 lg:px-10 lg:pt-10">
<%@ include file="/WEB-INF/partials/buyer-menu.jsp" %>

  <main class="flex min-w-0 flex-1 flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header class="flex flex-wrap items-end justify-between gap-3">
      <div>
        <h1 class="heading text-3xl font-bold leading-tight text-brand-700">عناويني</h1>
        <p class="mt-1.5 text-brand-600/80">العناوين التي تختار منها عند طلب التوصيل.</p>
      </div>
      <a href="${ctx}/buyer/addresses/new" class="grid h-11 place-items-center rounded-xl bg-brand-700 px-5 text-sm font-semibold text-white transition hover:bg-brand-800">إضافة عنوان</a>
    </header>

    <c:choose>
      <c:when test="${empty addresses}">
        <div class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-brand-200 bg-brand-50/60 px-6 py-12 text-center">
          <h2 class="text-xl font-bold text-brand-700">لم تضف أي عنوان بعد</h2>
          <p class="max-w-md text-brand-600/80">أضف عنواناً واحداً على الأقل لتطلب التوصيل إلى بيتك.</p>
          <a href="${ctx}/buyer/addresses/new" class="grid h-11 place-items-center rounded-xl bg-brand-700 px-5 text-sm font-semibold text-white transition hover:bg-brand-800">إضافة عنوان</a>
        </div>
      </c:when>
      <c:otherwise>
        <ul class="grid gap-4 md:grid-cols-2">
          <c:forEach var="a" items="${addresses}">
            <li class="flex flex-col gap-1 rounded-2xl border border-brand-100 bg-white p-4 sm:p-5">
              <strong class="text-lg"><c:out value="${a.city}" /></strong>
              <span><c:out value="${a.street}" /></span>
              <span class="text-brand-600/80"><c:out value="${a.details}" /></span>

              <a href="${ctx}/buyer/addresses/${a.id}/edit" class="mt-3 grid h-11 place-items-center self-start rounded-xl border border-brand-700 px-4 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">تعديل</a>

              <details class="group mt-2">
                <summary class="inline-grid h-11 cursor-pointer list-none place-items-center rounded-xl border border-brand-200 px-4 text-sm font-semibold text-red-700 transition hover:bg-red-50 group-open:hidden [&::-webkit-details-marker]:hidden">حذف</summary>
                <div role="alertdialog" aria-labelledby="del${a.id}" class="mt-1 flex flex-col gap-3 rounded-xl border border-red-200 bg-red-50 p-4">
                  <p id="del${a.id}" class="font-semibold text-red-700">حذف هذا العنوان؟ الطلبات السابقة لن تتأثر.</p>
                  <div class="flex flex-wrap gap-2">
                    <form action="${ctx}/buyer/addresses/${a.id}/delete" method="post">
                      <button type="submit" class="h-11 rounded-xl bg-red-700 px-4 text-sm font-semibold text-white transition hover:bg-red-800">نعم، احذف</button>
                    </form>
                    <a href="${ctx}/buyer/addresses" class="grid h-11 place-items-center rounded-xl border border-brand-700 bg-white px-4 text-sm font-semibold text-brand-700">تراجع</a>
                  </div>
                </div>
              </details>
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
