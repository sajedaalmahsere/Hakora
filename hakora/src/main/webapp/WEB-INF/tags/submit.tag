<%@ tag pageEncoding="UTF-8" body-content="empty" description="Full-width submit button with loading spinner" %>
<%--
  Usage: <hk:submit idleKey="login.submit" loadingKey="login.loading" />
  auth-form.js -> HakoraForm.setLoading(button, true/false) swaps the text and shows the spinner.
--%>
<%@ attribute name="idleKey" required="true" %>
<%@ attribute name="loadingKey" required="true" %>
<%@ attribute name="id" %>
<button id="${empty id ? 'submitBtn' : id}" type="submit"
        data-idle-key="${idleKey}" data-loading-key="${loadingKey}"
        class="flex w-full items-center justify-center gap-2 rounded-xl bg-brand-700 py-3.5 text-base font-semibold text-white shadow-sm transition hover:bg-brand-800 focus:outline-none focus:ring-4 focus:ring-brand-200 disabled:cursor-not-allowed disabled:bg-brand-200 disabled:text-brand-700">
  <span class="spinner hidden" aria-hidden="true"></span>
  <span data-btn-text data-i18n="${idleKey}"></span>
</button>
