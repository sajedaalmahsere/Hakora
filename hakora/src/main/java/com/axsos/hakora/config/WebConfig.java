package com.axsos.hakora.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import com.axsos.hakora.service.ImageStorageService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@Configuration
public class WebConfig implements WebMvcConfigurer {

    private final AuthInterceptor authInterceptor;
    private final ImageStorageService imageStorage;

    public WebConfig(AuthInterceptor authInterceptor, ImageStorageService imageStorage) {
        this.authInterceptor = authInterceptor;
        this.imageStorage = imageStorage;
    }

    /**
     * Pages that need a signed-in user. These are the account routes the frontend already links to:
     * /dashboard (navbar account button), /cart, /cart/add (navbar cart, product card "Add") and
     * /checkout (cart page «متابعة الشراء» – after login the buyer comes back to it).
     * Add new protected routes here when they are built.
     */
    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(authInterceptor)
                .addPathPatterns("/dashboard", "/dashboard/**", "/cart", "/cart/**", "/buyer/**",
                        "/checkout", "/checkout/**");

        // Extra safety headers for uploaded images (see addResourceHandlers below).
        registry.addInterceptor(new HandlerInterceptor() {
            @Override
            public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
                // The browser must use the file type we send (image/...) and never guess "this is HTML".
                response.setHeader("X-Content-Type-Options", "nosniff");
                // Even if a file were opened directly, it may not run scripts or load anything.
                response.setHeader("Content-Security-Policy", "default-src 'none'; img-src 'self'; style-src 'unsafe-inline'; sandbox");
                return true;
            }
        }).addPathPatterns(ImageStorageService.URL_PREFIX + "**");
    }

    /**
     * Uploaded product images: /uploads/products/abc.jpg is read from the upload folder on the disk.
     * These files are only SENT to the browser as they are (like a .css file). They are never run as code,
     * because the folder is outside the project and is not handled by the JSP engine.
     */
    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        registry.addResourceHandler(ImageStorageService.URL_PREFIX + "**")
                .addResourceLocations(imageStorage.getUploadDir().toUri().toString());
    }
}
