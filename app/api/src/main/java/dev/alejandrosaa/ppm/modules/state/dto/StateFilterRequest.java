package dev.alejandrosaa.ppm.modules.state.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record StateFilterRequest(
    @NotBlank(message = "")
    @Size(min = 1, max = 50)
    String name,

    @NotBlank(message = "")
    @Size(max = 255)
    String description
) {}