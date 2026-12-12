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
        class="flex min-h-[52px] w-full items-center justify-center gap-2 rounded-full bg-hk-green text-base font-medium text-white transition hover:bg-hk-ink disabled:cursor-not-allowed disabled:bg-hk-pale disabled:text-hk-green">
  <span class="spinner hidden" aria-hidden="true"></span>
  <span data-btn-text data-i18n="${idleKey}"></span>
</button>
