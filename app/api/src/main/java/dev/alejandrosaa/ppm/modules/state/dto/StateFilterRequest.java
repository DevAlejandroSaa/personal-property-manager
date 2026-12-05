package dev.alejandrosaa.ppm.modules.state.dto;

import jakarta.validation.constraints.Size;

public record StateFilterRequest(
    @Size(min = 1, max = 50)
    String name,

    @Size(max = 255)
    String description
) {}