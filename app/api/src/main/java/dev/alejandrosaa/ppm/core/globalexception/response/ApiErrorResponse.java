package dev.alejandrosaa.ppm.core.globalexception.response;

import java.time.OffsetDateTime;
import java.util.List;

import com.fasterxml.jackson.annotation.JsonInclude;

@JsonInclude(JsonInclude.Include.NON_EMPTY)
public record ApiErrorResponse(
    String type,
    String title,
    int status,
    String detail,
    String instance,
    String code,
    OffsetDateTime timestamp,
    List<ApiFieldError> errors
) {}