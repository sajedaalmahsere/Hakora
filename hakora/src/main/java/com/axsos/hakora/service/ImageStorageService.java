package com.axsos.hakora.service;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.List;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

/**
 * Saves product images on the disk and gives back the web address to store in Product.imageUrl.
 *
 * How it works:
 *   1. The browser sends the chosen file; Spring gives it to us as a MultipartFile.
 *   2. validate() checks the size and the REAL file type (the first bytes of the file),
 *      because the browser's "accept" attribute, the file name and the Content-Type can all be faked.
 *   3. save() writes the file into the upload folder with a NEW random name (we never use the user's file name),
 *      and returns "/uploads/products/<random>.jpg".
 *   4. That text is stored in Product.imageUrl. The image bytes are never stored in MySQL.
 *   5. WebConfig serves the folder at /uploads/products/** so <img src="..."> can show it.
 */
@Service
public class ImageStorageService {

    /** Start of every imageUrl that points to a file we saved. */
    public static final String URL_PREFIX = "/uploads/products/";

    public static final long MAX_SIZE = 5 * 1024 * 1024; // 5 MB

    private static final List<String> ALLOWED_CONTENT_TYPES =
            Arrays.asList("image/jpeg", "image/jpg", "image/png", "image/webp");

    /** The upload folder as a full path, e.g. C:\...\hakora\ uploads\products */
    private final Path uploadDir;

    public ImageStorageService(@Value("${hakora.upload-dir}") String uploadDir) throws IOException {
        this.uploadDir = Paths.get(uploadDir).toAbsolutePath().normalize();
        Files.createDirectories(this.uploadDir); // create the folder the first time
    }

    public Path getUploadDir() {
        return uploadDir;
    }

    /** true when the seller did not choose a file. */
    public boolean isEmpty(MultipartFile file) {
        return file == null || file.isEmpty();
    }

    /**
     * Checks an uploaded image.
     *
     * @return null when the image is OK, otherwise an error message for the form
     */
    public String validate(MultipartFile file) {
        if (isEmpty(file)) {
            return null; // the image is optional
        }
        if (file.getSize() > MAX_SIZE) {
            return "حجم الصورة كبير جداً. الحد الأقصى 5 ميغابايت.";
        }
        String contentType = file.getContentType();
        if (contentType == null || !ALLOWED_CONTENT_TYPES.contains(contentType.toLowerCase())) {
            return "نوع الملف غير مدعوم. اختر صورة JPG أو PNG أو WEBP.";
        }
        // The browser's Content-Type can be faked, so also look at the file's first bytes.
        if (detectExtension(file) == null) {
            return "الملف ليس صورة صالحة. اختر صورة JPG أو PNG أو WEBP.";
        }
        return null;
    }

    /**
     * Saves the image (call validate() first).
     *
     * @return the web address to store in Product.imageUrl, or null when no file was chosen
     */
    public String save(MultipartFile file) throws IOException {
        if (isEmpty(file)) {
            return null;
        }
        String extension = detectExtension(file);
        if (extension == null) {
            throw new IOException("Not a JPG, PNG or WEBP image");
        }

        // A new random name: the user's file name is never used, so it cannot contain "../"
        // or end in ".jsp", and it cannot overwrite another file.
        String fileName = UUID.randomUUID() + "." + extension;
        Path target = uploadDir.resolve(fileName).normalize();
        if (!target.getParent().equals(uploadDir)) {
            throw new IOException("Invalid upload path");
        }

        try (InputStream in = file.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        }
        return URL_PREFIX + fileName;
    }

    /**
     * Deletes an image we saved earlier. Links to other websites (old products) and null are ignored.
     */
    public void delete(String imageUrl) {
        if (imageUrl == null || !imageUrl.startsWith(URL_PREFIX)) {
            return;
        }
        String fileName = imageUrl.substring(URL_PREFIX.length());
        Path file = uploadDir.resolve(fileName).normalize();
        if (!file.getParent().equals(uploadDir)) {
            return; // something like "../../x" – never delete outside the upload folder
        }
        try {
            Files.deleteIfExists(file);
        } catch (IOException e) {
            // Not important enough to stop the request: the file just stays on the disk.
            System.err.println("Could not delete image " + file + ": " + e.getMessage());
        }
    }

    /**
     * Reads the first bytes of the file ("magic numbers") to find the real image type.
     *
     * @return "jpg", "png" or "webp", or null when the file is none of these
     */
    private String detectExtension(MultipartFile file) {
        byte[] head = new byte[12];
        int read;
        try (InputStream in = file.getInputStream()) {
            read = in.readNBytes(head, 0, head.length);
        } catch (IOException e) {
            return null;
        }
        if (read < 12) {
            return null;
        }
        return detectImageType(head);
    }

    /**
     * Looks at the first 12 bytes of a file ("magic numbers").
     * Also used by CertificateService, so both check images the same way.
     *
     * @return "jpg", "png" or "webp", or null when the bytes are none of these
     */
    public static String detectImageType(byte[] head) {
        if (head == null || head.length < 12) {
            return null;
        }
        // JPEG starts with FF D8 FF
        if ((head[0] & 0xFF) == 0xFF && (head[1] & 0xFF) == 0xD8 && (head[2] & 0xFF) == 0xFF) {
            return "jpg";
        }
        // PNG starts with 89 'P' 'N' 'G' 0D 0A 1A 0A
        if ((head[0] & 0xFF) == 0x89 && head[1] == 'P' && head[2] == 'N' && head[3] == 'G'
                && head[4] == 0x0D && head[5] == 0x0A && head[6] == 0x1A && head[7] == 0x0A) {
            return "png";
        }
        // WEBP starts with 'RIFF' (4 bytes), then the size (4 bytes), then 'WEBP'
        if (head[0] == 'R' && head[1] == 'I' && head[2] == 'F' && head[3] == 'F'
                && head[8] == 'W' && head[9] == 'E' && head[10] == 'B' && head[11] == 'P') {
            return "webp";
        }
        return null;
    }
}
