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

        // Remember the page so the user comes back to it after logging in (GET pages only).
        if ("GET".equals(request.getMethod())) {
            String path = request.getRequestURI().substring(request.getContextPath().length());
            String query = request.getQueryString();
            request.getSession(true).setAttribute(AuthSession.REDIRECT_AFTER_LOGIN, query == null ? path : path + "?" + query);
        } else {
            request.getSession(true).setAttribute(AuthSession.REDIRECT_AFTER_LOGIN, "/");
        }

        response.sendRedirect(request.getContextPath() + "/login");
        return false;
    }
}
