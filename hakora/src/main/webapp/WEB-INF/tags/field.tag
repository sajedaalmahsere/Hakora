<%@ tag pageEncoding="UTF-8" body-content="empty" description="Labelled text input with icon, help text and error message" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Usage:
    <hk:field id="email" type="email" labelKey="form.email" icon="mail"
              autocomplete="email" placeholder="name@example.com"
              value="${email}" errorKey="${fieldErrors.email}" />

  JS convention (auth-form.js): error box id = <id>Error, help id = <id>Help.
--%>
<%@ attribute name="id" required="true" %>
<%@ attribute name="labelKey" required="true" description="i18n key of the label" %>
<%@ attribute name="name" description="form field name (defaults to id)" %>
<%@ attribute name="type" description="text | email | tel | password (default text)" %>
<%@ attribute name="icon" description="mail | lock | user | phone" %>
<%@ attribute name="placeholder" %>
<%@ attribute name="placeholderKey" description="i18n key for a translated placeholder" %>
<%@ attribute name="autocomplete" %>
<%@ attribute name="value" %>
<%@ attribute name="dir" description="ltr (default) | rtl | auto" %>
<%@ attribute name="helpKey" description="i18n key of the hint under the field" %>
<%@ attribute name="errorKey" description="i18n key of a server-side error for this field" %>
<%@ attribute name="passwordToggle" type="java.lang.Boolean" description="show the eye button" %>

<c:set var="hasError" value="${not empty errorKey}" />
<c:set var="inputCls">hk-input block w-full rounded-xl border py-3 text-start text-brand-900 placeholder:text-brand-500/50 transition focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 ${empty icon ? 'pr-4' : 'pr-10'} ${passwordToggle ? 'pl-11' : 'pl-4'} ${hasError ? 'border-red-400 bg-red-50 focus:ring-red-200' : 'border-transparent bg-brand-50 focus:ring-brand-200'}</c:set>

<div>
  <label for="${id}" class="mb-2 block text-sm font-medium text-brand-800" data-i18n="${labelKey}"></label>
  <div class="relative">
    <c:if test="${not empty icon}">
      <span class="pointer-events-none absolute inset-y-0 right-3 flex items-center text-brand-500">
        <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <c:choose>
            <c:when test="${icon == 'mail'}"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/></c:when>
            <c:when test="${icon == 'lock'}"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></c:when>
            <c:when test="${icon == 'user'}"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.6-7 8-7s8 3 8 7"/></c:when>
            <c:when test="${icon == 'phone'}"><path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2Z"/></c:when>
          </c:choose>
        </svg>
      </span>
    </c:if>

    <input id="${id}" name="${empty name ? id : name}" type="${empty type ? 'text' : type}"
           dir="${empty dir ? 'ltr' : dir}"
           <c:if test="${not empty autocomplete}">autocomplete="${autocomplete}"</c:if>
           <c:if test="${not empty placeholder}">placeholder="<c:out value='${placeholder}'/>"</c:if>
           <c:if test="${not empty placeholderKey}">data-i18n-placeholder="${placeholderKey}"</c:if>
           <c:if test="${not empty value}">value="<c:out value='${value}'/>"</c:if>
           <c:if test="${hasError}">aria-invalid="true"</c:if>
           aria-describedby="${id}Error${empty helpKey ? '' : ' '.concat(id).concat('Help')}"
           class="${inputCls}">

    <c:if test="${passwordToggle}">
      <button type="button" data-toggle-password="${id}"
              class="absolute inset-y-0 left-2 my-auto grid h-8 w-8 place-items-center rounded-lg text-brand-500 transition hover:bg-brand-100 focus:outline-none focus:ring-2 focus:ring-brand-200"
              data-i18n-aria="form.showPassword" aria-label="Show password">
        <svg class="eye-open h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
          <path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/>
        </svg>
        <svg class="eye-closed hidden h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
          <path d="M3 3l18 18M10.6 5.1A10.5 10.5 0 0 1 12 5c6.5 0 10 7 10 7a17 17 0 0 1-3.2 4.2M6.6 6.6C3.9 8.4 2 12 2 12s3.5 7 10 7c1.8 0 3.4-.5 4.8-1.3M9.9 9.9a3 3 0 0 0 4.2 4.2"/>
        </svg>
      </button>
    </c:if>
  </div>

  <c:if test="${not empty helpKey}">
    <p id="${id}Help" class="mt-2 text-sm text-brand-600/80 ${hasError ? 'hidden' : ''}" data-i18n="${helpKey}"></p>
  </c:if>

  <p id="${id}Error" class="mt-2 ${hasError ? 'flex' : 'hidden'} items-center gap-1.5 text-sm text-red-600" aria-live="polite">
    <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
      <circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/>
    </svg>
    <span data-msg <c:if test="${hasError}">data-i18n="<c:out value='${errorKey}'/>"</c:if>></span>
  </p>
</div>
