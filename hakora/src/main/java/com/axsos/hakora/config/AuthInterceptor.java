package com.axsos.hakora.config;

import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** Sends signed-out visitors of protected pages (see WebConfig) to the login page. */
@Component
public class AuthInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        if (AuthSession.isSignedIn(request.getSession(false))) {
            return true;
        }

                // A background (AJAX) request must not be redirected to the login page, and must not change the
        // page saved for after login. It only gets "401 not signed in", and the JavaScript stops asking.
        if ("XMLHttpRequest".equals(request.getHeader("X-Requested-With"))) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return false;
        }

        // Remember the page so the user comes back to it after logging in (GET pages only).
        if ("GET".equals(request.getMethod())) {
            String path = request.getRequestURI().substring(request.getContextPath().length());
            String query = request.getQueryString();
            request.getSession(true).setAttribute(AuthSession.REDIRECT_AFTER_LOGIN, query == null ? path : path + "?" + query);
        } else {
            // A signed-out visitor clicked «أضف إلى السلة»: after login, go back to that product
            // (the click itself can't be repeated automatically – it was a POST).
            String path = request.getRequestURI().substring(request.getContextPath().length());
            String productId = request.getParameter("productId");
            String target = "/";
            if (path.equals("/cart/add") && productId != null && productId.matches("\\d{1,18}")) {
                target = "/products/" + productId; // digits only, so it is always a local path
            }
            request.getSession(true).setAttribute(AuthSession.REDIRECT_AFTER_LOGIN, target);
        }

        response.sendRedirect(request.getContextPath() + "/login");
        return false;
    }
}
