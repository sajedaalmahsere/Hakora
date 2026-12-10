<%@ page pageEncoding="UTF-8" %>
<%-- Shared <head> basics for every page: meta, fonts, Tailwind + theme, hakoura.css.
     Included by site-head.jsp (store pages) and auth-head.jsp (login / register).
     The including page sets ${pageTitle} first. --%>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${pageTitle}</title>

  <!-- Fonts: Cormorant Garamond + Amiri (headings), Jost + Tajawal (body) -->
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Amiri:wght@400;700&family=Cormorant+Garamond:wght@500;600;700&family=Jost:wght@300;400;500;600&family=Tajawal:wght@300;400;500;700&display=swap" rel="stylesheet">

  <!-- Design tokens and building blocks -->
  <link rel="stylesheet" href="${ctx}/css/hakoura.css">

  <!-- Tailwind (CDN) + shared theme (same colours as hakoura.css) -->
  <script src="https://cdn.tailwindcss.com"></script>
  <script src="${ctx}/js/tailwind-config.js"></script>
