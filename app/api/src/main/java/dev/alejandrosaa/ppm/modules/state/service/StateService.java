package dev.alejandrosaa.ppm.modules.state.service;

import java.util.UUID;

import dev.alejandrosaa.ppm.common.service.GenericService;
import dev.alejandrosaa.ppm.modules.state.dto.StateFilterRequest;
import dev.alejandrosaa.ppm.modules.state.dto.StateRequest;
import dev.alejandrosaa.ppm.modules.state.dto.StateResponse;

public interface StateService extends GenericService<
    UUID, 
    StateFilterRequest, 
    StateResponse, 
    StateRequest, 
    StateRequest, 
    StateRequest> {
}
