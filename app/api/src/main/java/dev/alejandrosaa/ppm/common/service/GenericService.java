package dev.alejandrosaa.ppm.common.service;

import java.util.UUID;

import dev.alejandrosaa.ppm.common.dto.delete.DeleteResponse;
import dev.alejandrosaa.ppm.common.dto.find.FindByRequest;
import dev.alejandrosaa.ppm.common.dto.pagination.PaginationRequest;
import dev.alejandrosaa.ppm.common.dto.pagination.PaginationResponse;

public interface GenericService<ID, F, R, C, U, P> {

    public PaginationResponse<R> filter(PaginationRequest<F> request);
    public R findBy(FindByRequest request);
    public R create(C request);
    public R update(UUID id, U request);
    public R patch(UUID id, P request);
    public DeleteResponse delete(UUID id);

}
