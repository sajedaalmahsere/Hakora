package com.axsos.hakora.config;

import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.multipart.MaxUploadSizeExceededException;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import jakarta.servlet.http.HttpServletRequest;

/**
 * When a file is bigger than spring.servlet.multipart.max-file-size (10 MB), Spring rejects the request
 * before it reaches SellerController. Instead of an error page, go back to the form with a message.
 * (Files between 5 MB and 10 MB reach the controller and get a normal form error from ImageStorageService.)
 */
@ControllerAdvice
public class UploadErrorHandler {

    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public String tooLarge(HttpServletRequest request, RedirectAttributes flash) {
        String path = request.getRequestURI().substring(request.getContextPath().length());
        // POST /seller/store (health certificate) -> back to the store profile
        if (path.equals("/seller/store")) {
            flash.addFlashAttribute("error", "حجم الملف كبير جداً. الحد الأقصى 5 ميغابايت.");
            return "redirect:/seller/store";
        }
        flash.addFlashAttribute("error", "حجم الصورة كبير جداً. الحد الأقصى 5 ميغابايت.");
        // POST /seller/products -> back to the "new" form, POST /seller/products/7 -> back to its edit form
        if (path.matches("/seller/products/\\d+")) {
            return "redirect:" + path + "/edit";
        }
        return "redirect:/seller/products/new";
    }
}
