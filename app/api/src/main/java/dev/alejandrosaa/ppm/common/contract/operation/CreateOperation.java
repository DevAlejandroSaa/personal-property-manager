package dev.alejandrosaa.ppm.common.contract.operation;

public interface CreateOperation<C, R> {

    R create(C request);

}
