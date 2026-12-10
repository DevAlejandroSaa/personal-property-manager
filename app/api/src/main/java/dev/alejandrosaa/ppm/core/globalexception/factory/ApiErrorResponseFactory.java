package dev.alejandrosaa.ppm.core.globalexception.factory;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;

import dev.alejandrosaa.ppm.core.globalexception.response.ApiErrorResponse;
import dev.alejandrosaa.ppm.core.globalexception.response.ApiFieldError;
import jakarta.servlet.http.HttpServletRequest;

@Component
public class ApiErrorResponseFactory {

    public ResponseEntity<ApiErrorResponse> create(
        HttpStatusCode status,
        String code,
        String detail,
        HttpServletRequest request
    ) {
        return create(status, code, detail, request, List.of());
    }

    public ResponseEntity<ApiErrorResponse> create(
        HttpStatusCode status,
        String code,
        String detail,
        HttpServletRequest request,
        List<ApiFieldError> errors
    ) {
        HttpStatus resolvedStatus = HttpStatus.resolve(status.value());

        String title = resolvedStatus != null
            ? resolvedStatus.getReasonPhrase()
            : "HTTP Error";

        ApiErrorResponse response = new ApiErrorResponse(
            "about:blank",
            title,
            status.value(),
            detail,
            request.getRequestURI(),
            code,
            OffsetDateTime.now(ZoneOffset.UTC),
            errors
        );

        return ResponseEntity.status(status).body(response);
    }
}