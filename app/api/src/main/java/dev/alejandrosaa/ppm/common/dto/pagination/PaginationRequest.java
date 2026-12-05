package dev.alejandrosaa.ppm.common.dto.pagination;

import java.util.List;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public record PaginationRequest<T>(
    @NotNull(message = "")
    @Valid
    T data,

    @Min(0)
    int page,

    @Min(1)
    int size,

    List<String> sort
) {}