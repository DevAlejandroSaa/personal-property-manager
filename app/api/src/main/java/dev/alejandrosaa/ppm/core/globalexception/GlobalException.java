package dev.alejandrosaa.ppm.core.globalexception;

import java.net.SocketTimeoutException;
import java.util.List;
import java.util.concurrent.TimeoutException;

import org.springframework.dao.DataAccessException;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.QueryTimeoutException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.HttpMediaTypeNotAcceptableException;
import org.springframework.web.HttpMediaTypeNotSupportedException;
import org.springframework.web.HttpRequestMethodNotSupportedException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.web.servlet.resource.NoResourceFoundException;

import dev.alejandrosaa.ppm.core.globalexception.exception.ApiException;
import dev.alejandrosaa.ppm.core.globalexception.factory.ApiErrorResponseFactory;
import dev.alejandrosaa.ppm.core.globalexception.response.ApiErrorResponse;
import dev.alejandrosaa.ppm.core.globalexception.response.ApiFieldError;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.ConstraintViolationException;

@RestControllerAdvice
public class GlobalException {

    private final ApiErrorResponseFactory responseFactory;

    public GlobalException(ApiErrorResponseFactory responseFactory) {
        this.responseFactory = responseFactory;
    }

    // ==========================================
    // API EXCEPTIONS
    // ==========================================

    @ExceptionHandler(ApiException.class)
    public ResponseEntity<ApiErrorResponse> handleApiException(ApiException exception, HttpServletRequest request) {
        return responseFactory.create(
            HttpStatus.BAD_REQUEST,
            "API_ERROR",
            exception.getMessage(),
            request
        );
    }

    // ==========================================
    // VALIDATION EXCEPTIONS
    // ==========================================

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiErrorResponse> handleMethodArgumentNotValid(MethodArgumentNotValidException exception, HttpServletRequest request) {
        List<ApiFieldError> errors = exception.getBindingResult()
            .getFieldErrors()
            .stream()
            .map(error -> new ApiFieldError(
                error.getField(),
                error.getDefaultMessage()
            ))
            .toList();

        return responseFactory.create(
            HttpStatus.BAD_REQUEST,
            "VALIDATION_ERROR",
            "Request validation failed.",
            request,
            errors
        );
    }

    @ExceptionHandler(ConstraintViolationException.class)
    public ResponseEntity<ApiErrorResponse> handleConstraintViolation(ConstraintViolationException exception, HttpServletRequest request) {
        List<ApiFieldError> errors = exception.getConstraintViolations()
            .stream()
            .map(error -> new ApiFieldError(
                error.getPropertyPath().toString(),
                error.getMessage()
            ))
            .toList();

        return responseFactory.create(
            HttpStatus.BAD_REQUEST,
            "VALIDATION_ERROR",
            "Request validation failed.",
            request,
            errors
        );
    }

    // ==========================================
    // HTTP REQUEST EXCEPTIONS
    // ==========================================

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<ApiErrorResponse> handleMessageNotReadable(HttpMessageNotReadableException exception, HttpServletRequest request) {
        return responseFactory.create(
            HttpStatus.BAD_REQUEST,
            "INVALID_REQUEST",
            "Request body is invalid or unreadable.",
            request
        );
    }

    @ExceptionHandler(MissingServletRequestParameterException.class)
    public ResponseEntity<ApiErrorResponse> handleMissingParameter(MissingServletRequestParameterException exception, HttpServletRequest request) {
        return responseFactory.create(
            HttpStatus.BAD_REQUEST,
            "MISSING_PARAMETER",
            "Required request parameter is missing.",
            request
        );
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<ApiErrorResponse> handleTypeMismatch(MethodArgumentTypeMismatchException exception, HttpServletRequest request) {
        return responseFactory.create(
            HttpStatus.BAD_REQUEST,
            "INVALID_PARAMETER",
            "Request parameter has an invalid value.",
            request
        );
    }

    @ExceptionHandler(NoResourceFoundException.class)
    public ResponseEntity<ApiErrorResponse> handleNoResourceFound(NoResourceFoundException exception, HttpServletRequest request) {
        return responseFactory.create(
            HttpStatus.NOT_FOUND,
            "RESOURCE_NOT_FOUND",
            "Requested resource was not found.",
            request
        );
    }

    @ExceptionHandler(HttpRequestMethodNotSupportedException.class)
    public ResponseEntity<ApiErrorResponse> handleMethodNotSupported(HttpRequestMethodNotSupportedException exception, HttpServletRequest request) {
        return responseFactory.create(
            HttpStatus.METHOD_NOT_ALLOWED,
            "METHOD_NOT_ALLOWED",
            "HTTP method is not supported for this resource.",
            request
        );
    }

    @ExceptionHandler(HttpMediaTypeNotSupportedException.class)
    public ResponseEntity<ApiErrorResponse> handleMediaTypeNotSupported(HttpMediaTypeNotSupportedException exception, HttpServletRequest request) {
        return responseFactory.create(
            HttpStatus.UNSUPPORTED_MEDIA_TYPE,
            "UNSUPPORTED_MEDIA_TYPE",
            "Request media type is not supported.",
            request
        );
    }

    @ExceptionHandler(HttpMediaTypeNotAcceptableException.class)
    public ResponseEntity<ApiErrorResponse> handleMediaTypeNotAcceptable(HttpMediaTypeNotAcceptableException exception, HttpServletRequest request) {
        return responseFactory.create(
            HttpStatus.NOT_ACCEPTABLE,
            "NOT_ACCEPTABLE",
            "Requested response media type is not acceptable.",
            request
        );
    }

    // ==========================================
    // DATABASE EXCEPTIONS
    // ==========================================

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<ApiErrorResponse> handleDataIntegrityViolation(DataIntegrityViolationException exception, HttpServletRequest request) {
        return responseFactory.create(
            HttpStatus.CONFLICT,
            "DATA_INTEGRITY_VIOLATION",
            "The operation violates a data integrity constraint.",
            request
        );
    }

    @ExceptionHandler(DataAccessResourceFailureException.class)
    public ResponseEntity<ApiErrorResponse> handleDatabaseUnavailable(
        DataAccessResourceFailureException exception,
        HttpServletRequest request
    ) {
        return responseFactory.create(
            HttpStatus.SERVICE_UNAVAILABLE,
            "DATABASE_UNAVAILABLE",
            "Database service is unavailable.",
            request
        );
    }

    @ExceptionHandler(QueryTimeoutException.class)
    public ResponseEntity<ApiErrorResponse> handleDatabaseTimeout(
        QueryTimeoutException exception,
        HttpServletRequest request
    ) {
        return responseFactory.create(
            HttpStatus.SERVICE_UNAVAILABLE,
            "DATABASE_TIMEOUT",
            "Database operation timed out.",
            request
        );
    }

    @ExceptionHandler(DataAccessException.class)
    public ResponseEntity<ApiErrorResponse> handleDataAccess(
        DataAccessException exception,
        HttpServletRequest request
    ) {
        return responseFactory.create(
            HttpStatus.INTERNAL_SERVER_ERROR,
            "DATABASE_ERROR",
            "A database operation could not be completed.",
            request
        );
    }

    // ==========================================
    // EXTERNAL SERVICE EXCEPTIONS
    // ==========================================

    @ExceptionHandler(ResourceAccessException.class)
    public ResponseEntity<ApiErrorResponse> handleResourceAccess(
        ResourceAccessException exception,
        HttpServletRequest request
    ) {
        boolean timeout = hasCause(exception, SocketTimeoutException.class)
            || hasCause(exception, TimeoutException.class);

        if (timeout) {
            return responseFactory.create(
                HttpStatus.GATEWAY_TIMEOUT,
                "EXTERNAL_SERVICE_TIMEOUT",
                "External service request timed out.",
                request
            );
        }

        return responseFactory.create(
            HttpStatus.SERVICE_UNAVAILABLE,
            "EXTERNAL_SERVICE_UNAVAILABLE",
            "External service is unavailable.",
            request
        );
    }

    // ==========================================
    // HTTP STATUS EXCEPTIONS
    // ==========================================

    @ExceptionHandler(ResponseStatusException.class)
    public ResponseEntity<ApiErrorResponse> handleResponseStatus(
        ResponseStatusException exception,
        HttpServletRequest request
    ) {
        String detail = exception.getReason() != null
            ? exception.getReason()
            : "Request could not be completed.";

        return responseFactory.create(
            exception.getStatusCode(),
            "HTTP_" + exception.getStatusCode().value(),
            detail,
            request
        );
    }

    // ==========================================
    // UNEXPECTED EXCEPTIONS
    // ==========================================

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ApiErrorResponse> handleUnexpected(
        Exception exception,
        HttpServletRequest request
    ) {
        return responseFactory.create(
            HttpStatus.INTERNAL_SERVER_ERROR,
            "INTERNAL_ERROR",
            "An unexpected error occurred.",
            request
        );
    }

    // ==========================================
    // PRIVATE METHODS
    // ==========================================

    private boolean hasCause(
        Throwable exception,
        Class<? extends Throwable> type
    ) {
        Throwable cause = exception;

        while (cause != null) {
            if (type.isInstance(cause)) {
                return true;
            }

            if (cause.getCause() == cause) {
                break;
            }

            cause = cause.getCause();
        }

        return false;
    }
}