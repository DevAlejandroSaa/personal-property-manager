package dev.alejandrosaa.ppm.modules.state.controller.v1;

import java.util.UUID;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.HttpStatus;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import dev.alejandrosaa.ppm.common.annotation.mapping.QueryMapping;
import dev.alejandrosaa.ppm.common.dto.delete.DeleteResponse;
import dev.alejandrosaa.ppm.common.dto.find.FindByRequest;
import dev.alejandrosaa.ppm.common.dto.pagination.PaginationRequest;
import dev.alejandrosaa.ppm.common.dto.pagination.PaginationResponse;
import dev.alejandrosaa.ppm.common.validation.group.CreateValidation;
import dev.alejandrosaa.ppm.common.validation.group.PatchValidation;
import dev.alejandrosaa.ppm.common.validation.group.UpdateValidation;
import dev.alejandrosaa.ppm.modules.state.dto.StateFilterRequest;
import dev.alejandrosaa.ppm.modules.state.dto.StateRequest;
import dev.alejandrosaa.ppm.modules.state.dto.StateResponse;
import dev.alejandrosaa.ppm.modules.state.service.v1.StateService;
import io.swagger.v3.oas.annotations.Operation;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;


@RestController
@RequestMapping("/v1/state")
@RequiredArgsConstructor
public class StateControllerImpl implements StateController {

    @Qualifier("v1/StateService")
    private final StateService stateService;

    @QueryMapping("")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.OK)
    @Override
    public PaginationResponse<StateResponse> filter(@Valid @RequestBody PaginationRequest<StateFilterRequest> request) {
        throw new UnsupportedOperationException("Unimplemented method 'filter'");
    }

    @QueryMapping("/find-by")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.OK)
    @Override
    public StateResponse findBy(@Valid @RequestBody FindByRequest request) {
        throw new UnsupportedOperationException("Unimplemented method 'findBy'");
    }

    @PostMapping("")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.CREATED)
    @Override
    public StateResponse create(@Validated(CreateValidation.class) @RequestBody StateRequest request) {
        throw new UnsupportedOperationException("Unimplemented method 'create'");
    }

    @PutMapping("/{id}")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.OK)
    @Override
    public StateResponse update(@PathVariable UUID id, @Validated(UpdateValidation.class) @RequestBody StateRequest request) {
        throw new UnsupportedOperationException("Unimplemented method 'update'");
    }

    @PatchMapping("/{id}")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.OK)
    @Override
    public StateResponse patch(@PathVariable UUID id, @Validated(PatchValidation.class) @RequestBody StateRequest request) {
        throw new UnsupportedOperationException("Unimplemented method 'patch'");
    }

    @DeleteMapping("/{id}")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.OK)
    @Override
    public DeleteResponse delete(@PathVariable UUID id) {
        throw new UnsupportedOperationException("Unimplemented method 'delete'");
    }

}
