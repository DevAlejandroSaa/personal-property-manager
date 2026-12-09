package dev.alejandrosaa.ppm.modules.state.dto;

import dev.alejandrosaa.ppm.common.validation.group.CreateValidation;
import dev.alejandrosaa.ppm.common.validation.group.PatchValidation;
import dev.alejandrosaa.ppm.common.validation.group.UpdateValidation;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record StateRequest(
    @NotNull(groups = {
        CreateValidation.class,
        UpdateValidation.class
    }, message = "")
    @Size(min = 1, max = 50, groups = {
        CreateValidation.class,
        UpdateValidation.class,
        PatchValidation.class
    })
    String name,

    @NotNull(groups = {
        CreateValidation.class,
        UpdateValidation.class
    }, message = "")
    @Size(max = 255, groups = {
        CreateValidation.class,
        UpdateValidation.class,
        PatchValidation.class
    })
    String description
) {}