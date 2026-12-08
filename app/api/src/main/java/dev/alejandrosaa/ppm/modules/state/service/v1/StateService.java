package dev.alejandrosaa.ppm.modules.state.service.v1;

import java.util.UUID;

import dev.alejandrosaa.ppm.common.contract.composition.CrudComposition;
import dev.alejandrosaa.ppm.modules.state.dto.StateFilterRequest;
import dev.alejandrosaa.ppm.modules.state.dto.StateRequest;
import dev.alejandrosaa.ppm.modules.state.dto.StateResponse;

public interface StateService extends CrudComposition<
    StateFilterRequest, 
    UUID, 
    StateResponse, 
    StateRequest,
    StateRequest, 
    StateRequest> {
}
