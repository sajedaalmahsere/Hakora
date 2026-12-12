<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Checkout – step ٢ «التوصيل أو الاستلام» of "Cart & checkout · Desktop"
  (GET/POST /checkout/delivery, CheckoutController.delivery / saveDelivery)

  Model:
    buyer         – the signed-in User (role BUYER)
    groups        – List<CartSellerGroup>: one per seller = one order
    cartTotal     – BigDecimal, sum of the orders (from PRODUCT.price)
    methods       – Map sellerId -> DELIVERY | PICKUP: the selected card per seller
                    (saved choice, or the only method a seller offers)
    methodErrors  – Map sellerId -> red message under that seller (after a POST with errors)
    usesDelivery  – true when at least one selected method is DELIVERY (shows «عنوان التوصيل»)
    addresses     – only this buyer's addresses (radio cards)
    selectedAddressId, addressError («اختر عنوان التوصيل.»)
    deliveryAddress – the selected Address when delivery is used (summary «التوصيل إلى»)
    addressForm, addressErrors (field -> message), editAddressId (set = editing), editorOpen
    instructions, instructionsError, maxInstructions (200), cities
    checkoutStep  – 2 (stepper + summary)

  ONE form for the whole step:
    method_<sellerId>  DELIVERY | PICKUP – a method the seller doesn't offer is a disabled card with the
                       reason as its description, and the server checks it again
    addressId          the chosen address (must be the buyer's own – checked on the server)
    instructions       optional, at most 200 characters
    editAddressId, city, street, details – the inline add / edit address form
  «التالي» -> POST /checkout/delivery;  «حفظ واستخدام هذا العنوان» -> POST /checkout/address (formaction).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="التوصيل أو الاستلام | حاكورة" />
<c:set var="cardCls" value="rounded-[24px] bg-white shadow-card" />
<c:set var="headingCls" value="font-semibold text-hk-ink" />
<%-- Radio card: the whole card is the <label>. Selected = 2px green border + light green background. --%>
<c:set var="radioCardCls" value="flex gap-3 rounded-2xl border border-hk-divider bg-white p-4 transition has-[:checked]:border-2 has-[:checked]:border-hk-green has-[:checked]:bg-hk-soft has-[:checked]:p-[15px] has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-hk-mint" />
<c:set var="radioOn" value="cursor-pointer hover:border-hk-mint" />
<c:set var="radioOff" value="cursor-not-allowed opacity-55" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-[1280px] flex-col gap-6 px-5 pb-16 pt-6 md:px-10 lg:px-20 lg:pt-8">
<%@ include file="/WEB-INF/partials/checkout-stepper.jsp" %>

  <div class="flex flex-col gap-6 md:flex-row md:items-start">

    <!-- ========== Main column ========== -->
    <form action="${ctx}/checkout/delivery" method="post" novalidate
          class="flex min-w-0 flex-col gap-5 md:flex-[2] lg:min-w-[560px]">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
      <%-- Pressing Enter in any field uses the FIRST submit button of the form: make that «التالي»
           (and not «حفظ واستخدام هذا العنوان», which comes earlier on the page). --%>
      <button type="submit" class="sr-only" tabindex="-1" aria-hidden="true">التالي</button>
      <header>
        <h1 class="${headingCls} text-3xl leading-tight">التوصيل أو الاستلام</h1>
        <p class="mt-1.5 text-hk-muted">اختر لكل بائع كيف تريد استلام طلبك منه.</p>
      </header>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

      <c:forEach var="group" items="${groups}">
        <c:set var="seller" value="${group.seller}" />
        <c:set var="sid" value="${seller.id}" />
        <c:set var="selected" value="${methods[sid]}" />
        <c:set var="methodError" value="${methodErrors[sid]}" />
        <div class="rounded-[24px] border bg-white p-5 shadow-card sm:p-6 ${not empty methodError ? 'border-hk-danger' : 'border-transparent'}">
          <fieldset ${not empty methodError ? 'aria-describedby="methodError-'.concat(sid).concat('"') : ''}>
            <legend class="mb-4 text-lg font-semibold text-hk-text">
              طلب من <c:out value="${seller.businessName}" /> · ${group.pieceCount} قطع · <fmt:formatNumber value="${group.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪
            </legend>

            <div class="grid gap-3 sm:grid-cols-2">
              <!-- Delivery -->
              <label class="${radioCardCls} ${seller.offersDelivery ? radioOn : radioOff}">
                <input type="radio" name="method_${sid}" value="DELIVERY" class="mt-1 h-5 w-5 shrink-0 accent-hk-green"
                       ${selected == 'DELIVERY' and seller.offersDelivery ? 'checked' : ''} ${seller.offersDelivery ? '' : 'disabled'}>
                <span class="flex flex-col gap-1">
                  <span class="font-semibold text-hk-text">توصيل</span>
                  <span class="text-sm text-hk-muted">
                    <c:choose>
                      <c:when test="${seller.offersDelivery}">يوصل البائع الطلب إلى عنوانك.</c:when>
                      <c:otherwise>هذا البائع لا يوفّر التوصيل.</c:otherwise>
                    </c:choose>
                  </span>
                </span>
              </label>

              <!-- Pickup -->
              <label class="${radioCardCls} ${seller.offersPickup ? radioOn : radioOff}">
                <input type="radio" name="method_${sid}" value="PICKUP" class="mt-1 h-5 w-5 shrink-0 accent-hk-green"
                       ${selected == 'PICKUP' and seller.offersPickup ? 'checked' : ''} ${seller.offersPickup ? '' : 'disabled'}>
                <span class="flex flex-col gap-1">
                  <span class="font-semibold text-hk-text">استلام</span>
                  <span class="text-sm text-hk-muted">
                    <c:choose>
                      <c:when test="${seller.offersPickup}">
                        تستلم الطلب بنفسك من البائع، ولا حاجة لعنوان توصيل.
                        <c:if test="${not empty seller.address or not empty seller.city}">
                          المكان: <c:out value="${seller.address}" /><c:if test="${not empty seller.address and not empty seller.city}">، </c:if><c:out value="${seller.city}" />
                        </c:if>
                        <c:if test="${not empty seller.user.phone}">
                          · هاتف البائع: <span dir="ltr"><c:out value="${seller.user.phone}" /></span>
                        </c:if>
                      </c:when>
                      <c:otherwise>هذا البائع لا يوفّر الاستلام.</c:otherwise>
                    </c:choose>
                  </span>
                </span>
              </label>
            </div>

            <c:if test="${not empty methodError}">
              <p id="methodError-${sid}" class="mt-3 flex items-center gap-1.5 text-sm font-semibold text-hk-danger" role="alert">
                <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
                <c:out value="${methodError}" />
              </p>
            </c:if>
          </fieldset>
        </div>
      </c:forEach>

      <%-- ===================== «عنوان التوصيل» (only when an order uses delivery) =====================
           Hidden while every order is pickup; the script at the bottom shows it as soon as a «توصيل»
           card is chosen. The server ignores the address when no order uses delivery. --%>
      <c:set var="editing" value="${not empty editAddressId}" />
      <c:set var="addrFieldCls" value="w-full rounded-xl border bg-white px-3.5 text-base text-hk-text placeholder:text-hk-muted/60 focus:outline-none focus:ring-2" />
      <section id="addressSection" class="rounded-[24px] border bg-white p-5 shadow-card sm:p-6 ${usesDelivery ? '' : 'hidden'} ${not empty addressError ? 'border-hk-danger' : 'border-transparent'}">
        <fieldset ${not empty addressError ? 'aria-describedby="addressError"' : ''}>
          <legend class="mb-1 text-lg font-semibold text-hk-text">عنوان التوصيل</legend>
          <p class="mb-4 text-sm text-hk-muted">
            المستلم: <c:out value="${buyer.fullName}" /> · <span dir="ltr"><c:out value="${buyer.phone}" /></span> (من بيانات حسابك)
          </p>

          <c:if test="${not empty addresses}">
            <div class="flex flex-col gap-3">
              <c:forEach var="a" items="${addresses}">
                <div class="flex items-center gap-2">
                  <label class="${radioCardCls} ${radioOn} min-w-0 flex-1">
                    <input type="radio" name="addressId" value="${a.id}" class="mt-1 h-5 w-5 shrink-0 accent-hk-green"
                           ${selectedAddressId == a.id ? 'checked' : ''}>
                    <span class="flex min-w-0 flex-col gap-0.5">
                      <span class="font-semibold text-hk-text"><c:out value="${a.city}" /><c:if test="${not empty a.street}"> · <c:out value="${a.street}" /></c:if></span>
                      <span class="text-sm text-hk-muted"><c:out value="${a.details}" /></span>
                    </span>
                  </label>
                  <%-- Without JavaScript this link opens the form with the address (?edit=id);
                       with JavaScript it fills the form below without reloading. --%>
                  <a href="${ctx}/checkout/delivery?edit=${a.id}#addressEditor" data-edit-address
                     data-id="${a.id}" data-city="<c:out value='${a.city}'/>" data-street="<c:out value='${a.street}'/>" data-details="<c:out value='${a.details}'/>"
                     class="grid h-11 shrink-0 place-items-center rounded-full border border-hk-green bg-white px-4 text-sm font-semibold text-hk-green transition hover:bg-hk-soft"
                     aria-label="تعديل العنوان <c:out value='${a.city}'/>">تعديل</a>
                </div>
              </c:forEach>
            </div>
          </c:if>

          <c:if test="${not empty addressError}">
            <p id="addressError" class="mt-3 flex items-center gap-1.5 text-sm font-semibold text-hk-danger" role="alert">
              <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
              <c:out value="${addressError}" />
            </p>
          </c:if>
        </fieldset>

        <!-- Inline add / edit form. Its button sends the whole step ٢ form to POST /checkout/address. -->
        <details id="addressEditor" class="mt-4" ${editorOpen ? 'open' : ''}>
          <summary class="inline-flex h-11 cursor-pointer list-none items-center rounded-full px-1 font-semibold text-hk-green hover:underline [&::-webkit-details-marker]:hidden">+ إضافة عنوان جديد</summary>

          <div class="mt-2 flex flex-col gap-4 rounded-2xl bg-hk-soft p-4">
            <input type="hidden" id="editAddressId" name="editAddressId" value="${editAddressId}">
            <h3 id="editorTitle" class="font-semibold text-hk-text ${editing ? '' : 'hidden'}">تعديل العنوان</h3>
            <p id="editorNote" class="rounded-xl bg-white px-3 py-2 text-sm text-hk-muted ${editing ? '' : 'hidden'}">سيتم تحديث العنوان في دفتر عناوينك. الطلبات السابقة تحتفظ بنسخة من عنوانها ولا تتغير.</p>

            <div class="grid gap-4 sm:grid-cols-2">
              <div class="flex flex-col gap-2">
                <label for="addrCity" class="text-sm font-semibold">المدينة</label>
                <select id="addrCity" name="city" class="h-12 ${addrFieldCls} ${not empty addressErrors.city ? 'border-hk-danger focus:ring-hk-danger/30' : 'border-hk-divider focus:border-hk-green focus:ring-hk-mint'}"
                        ${not empty addressErrors.city ? 'aria-invalid="true" aria-describedby="addrCityError"' : ''}>
                  <option value="">اختر المدينة</option>
                  <c:forEach var="city" items="${cities}">
                    <option value="${city}" ${addressForm.city == city ? 'selected' : ''}>${city}</option>
                  </c:forEach>
                </select>
                <c:if test="${not empty addressErrors.city}"><p id="addrCityError" class="text-sm font-medium text-hk-danger"><c:out value="${addressErrors.city}" /></p></c:if>
              </div>
              <div class="flex flex-col gap-2">
                <label for="addrStreet" class="text-sm font-semibold">الشارع</label>
                <input id="addrStreet" name="street" maxlength="255" placeholder="مثال: شارع رفيديا" value="<c:out value='${addressForm.street}'/>"
                       class="h-12 ${addrFieldCls} ${not empty addressErrors.street ? 'border-hk-danger focus:ring-hk-danger/30' : 'border-hk-divider focus:border-hk-green focus:ring-hk-mint'}"
                       ${not empty addressErrors.street ? 'aria-invalid="true" aria-describedby="addrStreetError"' : ''}>
                <c:if test="${not empty addressErrors.street}"><p id="addrStreetError" class="text-sm font-medium text-hk-danger"><c:out value="${addressErrors.street}" /></p></c:if>
              </div>
            </div>

            <div class="flex flex-col gap-2">
              <label for="addrDetails" class="text-sm font-semibold">تفاصيل العنوان</label>
              <textarea id="addrDetails" name="details" rows="3" maxlength="255" placeholder="الحي، رقم البناية، الطابق، تعليمات"
                        aria-describedby="addrDetailsHelp${not empty addressErrors.details ? ' addrDetailsError' : ''}" ${not empty addressErrors.details ? 'aria-invalid="true"' : ''}
                        class="min-h-24 py-2.5 ${addrFieldCls} ${not empty addressErrors.details ? 'border-hk-danger focus:ring-hk-danger/30' : 'border-hk-divider focus:border-hk-green focus:ring-hk-mint'}"><c:out value="${addressForm.details}" /></textarea>
              <p id="addrDetailsHelp" class="text-sm text-hk-muted">اكتب الحي ورقم البناية، والطابق وأي تعليمات توصيل.</p>
              <c:if test="${not empty addressErrors.details}"><p id="addrDetailsError" class="text-sm font-medium text-hk-danger"><c:out value="${addressErrors.details}" /></p></c:if>
            </div>

            <div class="flex flex-wrap gap-3">
              <button type="submit" formaction="${ctx}/checkout/address"
                      class="min-h-[52px] rounded-full bg-hk-green px-5 text-base font-semibold text-white transition hover:bg-hk-ink">حفظ واستخدام هذا العنوان</button>
              <a href="${ctx}/checkout/delivery" id="cancelEditor"
                 class="grid min-h-[52px] place-items-center rounded-full border border-hk-green bg-white px-5 text-base font-semibold text-hk-green transition hover:bg-hk-soft">إلغاء</a>
            </div>
          </div>
        </details>

        <!-- Delivery instructions (optional, max 200) -->
        <div class="mt-5 flex flex-col gap-2 border-t border-hk-divider pt-5">
          <label for="instructions" class="text-sm font-semibold">تعليمات التوصيل لهذا الطلب (اختياري)</label>
          <textarea id="instructions" name="instructions" rows="2" maxlength="${maxInstructions}" placeholder="مثال: الرجاء الاتصال قبل الوصول بربع ساعة"
                    aria-describedby="instructionsCount${not empty instructionsError ? ' instructionsError' : ''}" ${not empty instructionsError ? 'aria-invalid="true"' : ''}
                    class="min-h-20 py-2.5 ${addrFieldCls} ${not empty instructionsError ? 'border-hk-danger focus:ring-hk-danger/30' : 'border-hk-divider focus:border-hk-green focus:ring-hk-mint'}"><c:out value="${instructions}" /></textarea>
          <p id="instructionsCount" class="self-end text-sm text-hk-muted" dir="ltr"><span id="instructionsUsed">${empty instructions ? 0 : instructions.length()}</span> / ${maxInstructions}</p>
          <c:if test="${not empty instructionsError}"><p id="instructionsError" class="text-sm font-medium text-hk-danger" role="alert"><c:out value="${instructionsError}" /></p></c:if>
        </div>
      </section>

      <!-- Button row: back + next -->
      <div class="flex flex-wrap items-center justify-between gap-3 border-t border-hk-divider pt-5">
        <a href="${ctx}/cart" class="grid min-h-[52px] place-items-center rounded-full border border-hk-strong bg-white px-6 text-base font-semibold text-hk-ink transition hover:bg-hk-soft">العودة إلى السلة</a>
        <button type="submit" class="min-h-[52px] rounded-full bg-hk-green px-8 text-base font-semibold text-white transition hover:bg-hk-ink">التالي</button>
      </div>
    </form>

    <!-- ========== Summary sidebar ========== -->
    <div class="md:flex-1 lg:min-w-[300px]">
<%@ include file="/WEB-INF/partials/checkout-summary.jsp" %>
    </div>
  </div>
</main>

<script>
  // Small helpers for step ٢. The page also works without them (see the comments above).
  (function () {
    // 1) Show «عنوان التوصيل» only while at least one «توصيل» card is selected.
    var section = document.getElementById('addressSection');
    var methodRadios = document.querySelectorAll('input[type="radio"][name^="method_"]');
    function toggleAddressSection() {
      var delivery = false;
      for (var i = 0; i < methodRadios.length; i++) {
        if (methodRadios[i].checked && methodRadios[i].value === 'DELIVERY') {
          delivery = true;
        }
      }
      section.classList.toggle('hidden', !delivery);
    }
    for (var i = 0; i < methodRadios.length; i++) {
      methodRadios[i].addEventListener('change', toggleAddressSection);
    }

    // 2) The add / edit address form: «تعديل» fills it, «إلغاء» empties and closes it.
    var editor = document.getElementById('addressEditor');
    function setEditor(id, city, street, details) {
      document.getElementById('editAddressId').value = id;
      document.getElementById('addrCity').value = city;
      document.getElementById('addrStreet').value = street;
      document.getElementById('addrDetails').value = details;
      var editing = id !== '';
      document.getElementById('editorTitle').classList.toggle('hidden', !editing);
      document.getElementById('editorNote').classList.toggle('hidden', !editing);
    }
    var editLinks = document.querySelectorAll('[data-edit-address]');
    for (var j = 0; j < editLinks.length; j++) {
      editLinks[j].addEventListener('click', function (event) {
        event.preventDefault();
        var link = event.currentTarget;
        setEditor(link.dataset.id, link.dataset.city, link.dataset.street, link.dataset.details);
        editor.open = true;
        document.getElementById('addrCity').focus();
      });
    }
    // «+ إضافة عنوان جديد» while editing: switch the form back to a new, empty address.
    editor.querySelector('summary').addEventListener('click', function (event) {
      if (document.getElementById('editAddressId').value !== '') {
        setEditor('', '', '', '');
        if (editor.open) {
          event.preventDefault(); // keep it open, now as a new address
        }
      }
    });
    document.getElementById('cancelEditor').addEventListener('click', function (event) {
      event.preventDefault();
      setEditor('', '', '', '');
      editor.open = false;
    });

    // 3) Character counter of the delivery instructions.
    var instructions = document.getElementById('instructions');
    instructions.addEventListener('input', function () {
      document.getElementById('instructionsUsed').textContent = instructions.value.length;
    });
  })();
</script>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
