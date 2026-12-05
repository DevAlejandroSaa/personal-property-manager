package dev.alejandrosaa.ppm.modules.state.service.impl;

import java.util.UUID;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;

import dev.alejandrosaa.ppm.common.dto.delete.DeleteResponse;
import dev.alejandrosaa.ppm.common.dto.find.FindByRequest;
import dev.alejandrosaa.ppm.common.dto.pagination.PaginationRequest;
import dev.alejandrosaa.ppm.common.dto.pagination.PaginationResponse;
import dev.alejandrosaa.ppm.modules.state.dto.StateFilterRequest;
import dev.alejandrosaa.ppm.modules.state.dto.StateRequest;
import dev.alejandrosaa.ppm.modules.state.dto.StateResponse;
import dev.alejandrosaa.ppm.modules.state.service.StateService;

@Service
@Qualifier("v1/StateService")
public class StateServiceImpl implements StateService {

    @Override
    public PaginationResponse<StateResponse> filter(PaginationRequest<StateFilterRequest> request) {
        throw new UnsupportedOperationException("Unimplemented method 'filter'");
    }

    @Override
    public StateResponse findBy(FindByRequest request) {
        throw new UnsupportedOperationException("Unimplemented method 'findBy'");
    }

    @Override
    public StateResponse create(StateRequest request) {
        throw new UnsupportedOperationException("Unimplemented method 'create'");
    }

    @Override
    public StateResponse update(UUID id, StateRequest request) {
        throw new UnsupportedOperationException("Unimplemented method 'update'");
    }

    @Override
    public StateResponse patch(UUID id, StateRequest request) {
        throw new UnsupportedOperationException("Unimplemented method 'patch'");
    }

    @Override
    public DeleteResponse delete(UUID id) {
        throw new UnsupportedOperationException("Unimplemented method 'delete'");
    }

}
