package dev.alejandrosaa.ppm.modules.state.controller;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import dev.alejandrosaa.ppm.common.annotation.mapping.QueryMapping;
import dev.alejandrosaa.ppm.modules.state.service.StateService;
import io.swagger.v3.oas.annotations.Operation;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/v1/state")
@RequiredArgsConstructor
public class StateController {

    @Qualifier("v1/StateService")
    private final StateService stateService;

    @QueryMapping("/filter")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.OK)
    public String filter() {
        return "filter";
    }

    @QueryMapping("/find-by")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.OK)
    public String findBy() {
        return "findBy";
    }

    @PostMapping("/")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.CREATED)
    public String create() {
        return "create";
    }

    @PutMapping("/{id}")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.OK)
    public String update() {
        return "update";
    }

    @PatchMapping("/{id}")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.OK)
    public String patch() {
        return "patch";
    }

    @DeleteMapping("/{id}")
    @Operation(
        summary = "",
        description = "",
        operationId = "",
        tags = {}
    )
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public String delete() {
        return "delete";
    }
    
    
}
