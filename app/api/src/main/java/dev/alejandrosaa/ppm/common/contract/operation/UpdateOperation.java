package dev.alejandrosaa.ppm.common.contract.operation;

public interface UpdateOperation<ID, U, R> {

    R update(ID id, U request);

}
