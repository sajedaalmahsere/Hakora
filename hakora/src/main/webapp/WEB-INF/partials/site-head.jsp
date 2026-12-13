<%@ page pageEncoding="UTF-8" %>
<%-- Shared <head> content for the store pages (home, products, product details, cart, ...).
     The including page sets ${pageTitle} first, then adds its own page script after this include. --%>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${pageTitle}</title>

  <!-- Font: Readex Pro (Arabic + English, 300–700) -->
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Readex+Pro:wght@300;400;500;600;700&display=swap" rel="stylesheet">

  <!-- Tailwind (CDN) + shared theme -->
  <script src="https://cdn.tailwindcss.com"></script>
  <script src="${ctx}/js/tailwind-config.js"></script>

  <!-- Shared styles & scripts -->
  <link rel="stylesheet" href="${ctx}/css/site.css">
  <script src="${ctx}/js/i18n.js"></script>
  <script src="${ctx}/js/site.js" defer></script>
   <script src="${ctx}/js/i18n-auto.js" defer></script>
  <script src="${ctx}/js/currency.js" defer></script>
  <script src="${ctx}/js/notifications.js" defer></script>
