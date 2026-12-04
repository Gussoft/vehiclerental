package pe.rentcar.exception;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.ConstraintViolationException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.*;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;
import java.util.*;

@RestControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ApiError> notFound(ResourceNotFoundException e, HttpServletRequest r) {
        return response(HttpStatus.NOT_FOUND, e.getMessage(), r, Map.of());
    }

    @ExceptionHandler(BusinessException.class)
    public ResponseEntity<ApiError> business(BusinessException e, HttpServletRequest r) {
        return response(e.getStatus(), e.getMessage(), r, Map.of());
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiError> validation(MethodArgumentNotValidException e, HttpServletRequest r) {
        Map<String, String> errors = new LinkedHashMap<>();
        for (FieldError f : e.getBindingResult().getFieldErrors()) errors.put(f.getField(), f.getDefaultMessage());
        return response(HttpStatus.BAD_REQUEST, "Datos de entrada inválidos", r, errors);
    }

    @ExceptionHandler(ConstraintViolationException.class)
    public ResponseEntity<ApiError> badRequest(Exception e, HttpServletRequest r) {
        return response(HttpStatus.BAD_REQUEST, "Solicitud inválida: revise los parámetros y valores enviados", r, Map.of());
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<ApiError> conflict(DataIntegrityViolationException e, HttpServletRequest r) {
        return response(HttpStatus.CONFLICT, "Existe un registro relacionado o un dato único duplicado", r, Map.of());
    }

    @ExceptionHandler({BadCredentialsException.class})
    public ResponseEntity<ApiError> unauthorized(Exception e, HttpServletRequest r) {
        return response(HttpStatus.UNAUTHORIZED, "Credenciales inválidas", r, Map.of());
    }

    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<ApiError> forbidden(Exception e, HttpServletRequest r) {
        return response(HttpStatus.FORBIDDEN, "No tiene permisos para realizar esta operación", r, Map.of());
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ApiError> unexpected(Exception e, HttpServletRequest r) {
        return response(HttpStatus.INTERNAL_SERVER_ERROR, "Ocurrió un error interno", r, Map.of());
    }

    private ResponseEntity<ApiError> response(HttpStatus s, String m, HttpServletRequest r, Map<String, String> v) {
        return ResponseEntity.status(s).body(new ApiError(Instant.now(), s.value(), s.getReasonPhrase(), m, r.getRequestURI(), v));
    }
}
