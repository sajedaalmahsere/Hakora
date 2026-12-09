package com.axsos.hakora.config;

import com.axsos.hakora.model.User;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * The session keys the JSPs read (see WEB-INF/partials/site-header.jsp) and the sign-in step.
 */
public final class AuthSession {

    public static final String USER_ID = "userId";
    public static final String USER_NAME = "userName";
    public static final String USER_ROLE = "userRole";
    /** Page a signed-out visitor asked for; set by AuthInterceptor, used after login. */
    public static final String REDIRECT_AFTER_LOGIN = "redirectAfterLogin";

    private AuthSession() {
    }

    public static boolean isSignedIn(HttpSession session) {
        return session != null && session.getAttribute(USER_ID) != null;
    }

    /**
     * Stores the user in the session and returns where to go next
     * (the page that required login, otherwise the home page).
     */
    public static String signIn(HttpServletRequest request, User user) {
        HttpSession session = request.getSession(true);
        Object target = session.getAttribute(REDIRECT_AFTER_LOGIN);
        session.removeAttribute(REDIRECT_AFTER_LOGIN);

        request.changeSessionId(); // new session id after login (prevents session fixation)
        session.setAttribute(USER_ID, user.getId());
        session.setAttribute(USER_NAME, user.getFullName());
        session.setAttribute(USER_ROLE, user.getRole());

        // only ever a local path saved by AuthInterceptor – never an external URL
        if (target instanceof String path && path.startsWith("/") && !path.startsWith("//")) {
            return path;
        }
        return "/";
    }
}
