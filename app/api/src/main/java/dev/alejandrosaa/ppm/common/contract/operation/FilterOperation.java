package dev.alejandrosaa.ppm.common.contract.operation;

import dev.alejandrosaa.ppm.common.dto.pagination.PaginationRequest;
import dev.alejandrosaa.ppm.common.dto.pagination.PaginationResponse;

public interface FilterOperation<F, R> {

    PaginationResponse<R> filter(PaginationRequest<F> request);

}
