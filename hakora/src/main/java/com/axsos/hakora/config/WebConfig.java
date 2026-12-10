package com.axsos.hakora.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class WebConfig implements WebMvcConfigurer {

    private final AuthInterceptor authInterceptor;

    public WebConfig(AuthInterceptor authInterceptor) {
        this.authInterceptor = authInterceptor;
    }

    /**
     * Pages that need a signed-in user. These are the account routes the frontend already links to:
     * /dashboard (navbar account button) and /cart, /cart/add (navbar cart, product card "Add").
     * Add new protected routes here when they are built.
     */
    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(authInterceptor)
                .addPathPatterns("/dashboard", "/dashboard/**", "/cart", "/cart/**", "/buyer/**");
    }

    .addPathPatterns("/dashboard", "/dashboard/**", "/cart", "/cart/**", "/buyer/**", "/seller/**");
}
