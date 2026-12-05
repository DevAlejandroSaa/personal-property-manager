package dev.alejandrosaa.ppm.common.dto.find;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record FindByRequest(
    @NotBlank
    String field,

    @NotNull
    String value
) {}