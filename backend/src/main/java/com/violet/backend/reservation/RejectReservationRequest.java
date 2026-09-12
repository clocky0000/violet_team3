package com.violet.backend.reservation;

import jakarta.validation.constraints.Size;
import jakarta.validation.constraints.NotBlank;

public record RejectReservationRequest(@NotBlank @Size(max = 500) String reason) {
}
