package dev.alejandrosaa.ppm.core.globalexception.response;

public record ApiFieldError(
    String field,
    String message
) {}