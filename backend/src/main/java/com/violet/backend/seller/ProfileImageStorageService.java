package com.violet.backend.seller;

import com.violet.backend.common.BadRequestException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Map;
import java.util.UUID;

@Service
public class ProfileImageStorageService {
    private static final long MAX_SIZE = 5 * 1024 * 1024;
    private static final Map<String, String> EXTENSIONS = Map.of(
            "image/jpeg", ".jpg",
            "image/png", ".png",
            "image/webp", ".webp",
            "image/gif", ".gif"
    );

    private final Path uploadRoot;
    private final String backendBaseUrl;

    public ProfileImageStorageService(
            @Value("${app.upload-dir:./uploads}") String uploadDir,
            @Value("${app.backend-base-url:http://localhost:8080}") String backendBaseUrl
    ) {
        this.uploadRoot = Paths.get(uploadDir).toAbsolutePath().normalize();
        this.backendBaseUrl = backendBaseUrl.replaceAll("/$", "");
    }

    public ProfileImageDtos.UploadResponse store(Long sellerId, MultipartFile file) {
        if (file == null || file.isEmpty()) throw new BadRequestException("프로필 이미지를 선택해 주세요.");
        if (file.getSize() > MAX_SIZE) throw new BadRequestException("프로필 이미지는 5MB 이하만 업로드할 수 있습니다.");
        String contentType = file.getContentType();
        String extension = EXTENSIONS.get(contentType);
        if (extension == null) throw new BadRequestException("JPG, PNG, WEBP, GIF 이미지만 업로드할 수 있습니다.");

        Path sellerDirectory = uploadRoot.resolve("profile").resolve(String.valueOf(sellerId)).normalize();
        if (!sellerDirectory.startsWith(uploadRoot)) throw new BadRequestException("업로드 경로가 올바르지 않습니다.");
        try {
            Files.createDirectories(sellerDirectory);
            String storedFilename = UUID.randomUUID() + extension;
            Path target = sellerDirectory.resolve(storedFilename).normalize();
            if (!target.startsWith(sellerDirectory)) throw new BadRequestException("업로드 경로가 올바르지 않습니다.");
            try (InputStream input = file.getInputStream()) {
                Files.copy(input, target, StandardCopyOption.REPLACE_EXISTING);
            }
            String url = backendBaseUrl + "/uploads/profile/" + sellerId + "/" + storedFilename;
            return new ProfileImageDtos.UploadResponse(url, file.getOriginalFilename(), contentType, file.getSize());
        } catch (IOException e) {
            throw new IllegalStateException("프로필 이미지를 저장하지 못했습니다.", e);
        }
    }

    public Path uploadRoot() {
        return uploadRoot;
    }
}
