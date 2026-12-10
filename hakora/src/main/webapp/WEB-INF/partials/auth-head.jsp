<%@ page pageEncoding="UTF-8" %>
<%-- Shared <head> content for the login / register pages.
     The including page sets ${pageTitle} before including this file,
     and adds its own page script after it. --%>
<%@ include file="/WEB-INF/partials/head.jsp" %>

  <!-- Shared styles & scripts -->
  <link rel="stylesheet" href="${ctx}/css/auth.css">
  <script src="${ctx}/js/i18n.js"></script>
  <script src="${ctx}/js/auth-form.js" defer></script>
