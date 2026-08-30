package com.violet.backend.seller;

public final class ProfileImageDtos {
    private ProfileImageDtos() {
    }

    public record UploadResponse(
            String profileImageUrl,
            String originalFilename,
            String contentType,
            long size
    ) {
    }
}
