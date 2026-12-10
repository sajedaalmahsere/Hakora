<%@ page pageEncoding="UTF-8" %>
<%-- Shared <head> content for the store pages (home, products, product details, cart, ...).
     The including page sets ${pageTitle} first, then adds its own page script after this include. --%>
<%@ include file="/WEB-INF/partials/head.jsp" %>

  <!-- Shared styles & scripts -->
  <link rel="stylesheet" href="${ctx}/css/site.css">
  <script src="${ctx}/js/i18n.js"></script>
  <script src="${ctx}/js/site.js" defer></script>
   <script src="${ctx}/js/i18n-auto.js" defer></script>
