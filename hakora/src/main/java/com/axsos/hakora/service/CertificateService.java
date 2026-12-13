package com.axsos.hakora.service;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.axsos.hakora.model.SellerProfile;

/**
 * Health certificates of home producers (PDF, JPG, PNG or WEBP, max 5 MB).
 *
 * The files are PRIVATE: they are saved in hakora.certificate-dir, a folder that is NOT
 * served as static files (unlike /uploads/products). The only way to open one is through
 * SellerController (the owner) or AdminController (the admin), which read the file name from the database.
 */
@Service
public class CertificateService {

    public static final long MAX_SIZE = 5 * 1024 * 1024; // 5 MB

    /** A certificate that ends in this many days (or fewer) is "ending soon". */
    public static final int SOON_DAYS = 30;

    // The 4 statuses (shown as chips on the store page and the admin pages)
    public static final String NONE = "NONE";
    public static final String VALID = "VALID";
    public static final String SOON = "SOON";
    public static final String EXPIRED = "EXPIRED";

    /** The private folder as a full path, e.g. C:\...\hakora\ uploads\certificates */
    private final Path certificateDir;

    public CertificateService(@Value("${hakora.certificate-dir}") String certificateDir) throws IOException {
        this.certificateDir = Paths.get(certificateDir).toAbsolutePath().normalize();
        Files.createDirectories(this.certificateDir); // create the folder the first time
    }

    /** true when the seller did not choose a file. */
    public boolean isEmpty(MultipartFile file) {
        return file == null || file.isEmpty();
    }

    /**
     * Checks an uploaded certificate: size and the REAL type (the first bytes of the file).
     *
     * @return null when the file is OK, otherwise an error message for the form
     */
    public String validate(MultipartFile file) {
        if (isEmpty(file)) {
            return null; // the certificate is optional
        }
        if (file.getSize() > MAX_SIZE) {
            return "حجم الملف كبير جداً. الحد الأقصى 5 ميغابايت.";
        }
        if (detectExtension(file) == null) {
            return "نوع الملف غير مدعوم. اختر ملف PDF أو صورة JPG أو PNG أو WEBP.";
        }
        return null;
    }

    /**
     * Saves the certificate in the private folder (call validate() first).
     *
     * @return the new random file name to store in SellerProfile.healthCertificatePath
     */
    public String save(MultipartFile file) throws IOException {
        String extension = detectExtension(file);
        if (extension == null) {
            throw new IOException("Not a PDF, JPG, PNG or WEBP file");
        }
        // A new random name: the user's file name is never used.
        String fileName = UUID.randomUUID() + "." + extension;
        Path target = certificateDir.resolve(fileName).normalize();
        if (!target.getParent().equals(certificateDir)) {
            throw new IOException("Invalid certificate path");
        }
        try (InputStream in = file.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        }
        return fileName;
    }

    /** Deletes a saved certificate. null or a strange name is ignored. */
    public void delete(String fileName) {
        Path file = find(fileName);
        if (file == null) {
            return;
        }
        try {
            Files.deleteIfExists(file);
        } catch (IOException e) {
            // Not important enough to stop the request: the file just stays on the disk.
            System.err.println("Could not delete certificate " + file + ": " + e.getMessage());
        }
    }

    /**
     * The file on the disk for a name stored in the database.
     *
     * @return the path, or null when the name is empty, points outside the folder, or the file is missing
     */
    public Path find(String fileName) {
        if (fileName == null || fileName.isEmpty()) {
            return null;
        }
        Path file = certificateDir.resolve(fileName).normalize();
        if (!certificateDir.equals(file.getParent())) {
            return null; // something like "../../x" – never leave the certificate folder
        }
        if (!Files.isRegularFile(file)) {
            return null;
        }
        return file;
    }

    /** The Content-Type to send for a saved certificate, from its extension. */
    public String contentType(String fileName) {
        String type = typeOf(fileName);
        if (type.equals("PDF")) {
            return "application/pdf";
        } else if (type.equals("PNG")) {
            return "image/png";
        } else if (type.equals("WEBP")) {
            return "image/webp";
        } else {
            return "image/jpeg";
        }
    }

    /**
     * The certificate file of a store, ready to send to the browser (owner page and admin page).
     * The file is found ONLY by the name saved in the database, never by a name from the URL.
     *
     * @return the file (opens in the browser tab), or 404 when the store is not a home producer or has no file
     */
    public ResponseEntity<Resource> fileResponse(SellerProfile profile) {
        if (!isHomeProducer(profile)) {
            return ResponseEntity.notFound().build();
        }
        String fileName = profile.getHealthCertificatePath();
        Path file = find(fileName);
        if (file == null) {
            return ResponseEntity.notFound().build();
        }
        String downloadName = "health-certificate." + typeOf(fileName).toLowerCase();
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(contentType(fileName)))
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + downloadName + "\"")
                .header("X-Content-Type-Options", "nosniff")
                .header(HttpHeaders.CACHE_CONTROL, "private, no-store")
                .body(new FileSystemResource(file));
    }

    /** "PDF", "JPG", "PNG" or "WEBP" (shown on the page instead of the file name). */
    public String typeOf(String fileName) {
        if (fileName == null) {
            return "";
        }
        int dot = fileName.lastIndexOf('.');
        if (dot < 0) {
            return "";
        }
        return fileName.substring(dot + 1).toUpperCase();
    }

    /** true for «منتج منزلي». Only home producers use certificates. */
    public boolean isHomeProducer(SellerProfile profile) {
        return profile != null && "HOME_PRODUCER".equals(profile.getSellerType());
    }

    /**
     * The certificate status. This is the ONE place that decides it (store page and admin pages).
     *
     * @return NONE (not a home producer, or no file), EXPIRED (the date has passed),
     *         SOON (ends in 30 days or less), or VALID (more than 30 days, or no date given)
     */
    public String statusOf(SellerProfile profile) {
        if (!isHomeProducer(profile)) {
            return NONE;
        }
        return statusOf(profile.getHealthCertificatePath(), profile.getHealthCertificateExpiry());
    }

    /** Same rule, without the seller type check (the store page uses it while the seller switches type). */
    public String statusOf(String fileName, LocalDate expiry) {
        if (fileName == null) {
            return NONE;
        }
        if (expiry == null) {
            return VALID;
        }
        LocalDate today = LocalDate.now();
        if (expiry.isBefore(today)) {
            return EXPIRED;
        }
        long daysLeft = ChronoUnit.DAYS.between(today, expiry);
        if (daysLeft <= SOON_DAYS) {
            return SOON;
        }
        return VALID;
    }

    /**
     * Reads the first bytes of the file to find the real type.
     *
     * @return "pdf", "jpg", "png" or "webp", or null when the file is none of these
     */
    private String detectExtension(MultipartFile file) {
        byte[] head = new byte[12];
        int read;
        try (InputStream in = file.getInputStream()) {
            read = in.readNBytes(head, 0, head.length);
        } catch (IOException e) {
            return null;
        }
        // PDF starts with "%PDF-"
        if (read >= 5 && head[0] == '%' && head[1] == 'P' && head[2] == 'D' && head[3] == 'F' && head[4] == '-') {
            return "pdf";
        }
        if (read < 12) {
            return null;
        }
        // JPG, PNG, WEBP: the same check as product images
        return ImageStorageService.detectImageType(head);
    }
}
