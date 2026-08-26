package com.violet.backend.reservation;

import jakarta.validation.constraints.Size;

public record RejectReservationRequest(@Size(max = 500) String reason) {
}
