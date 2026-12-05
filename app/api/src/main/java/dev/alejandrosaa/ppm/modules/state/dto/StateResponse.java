package dev.alejandrosaa.ppm.modules.state.dto;

import java.time.LocalDateTime;
import java.util.UUID;

public record StateResponse(
    UUID id,
    String name,
    String description,
    LocalDateTime createdAt,
    LocalDateTime updatedAt
) {}