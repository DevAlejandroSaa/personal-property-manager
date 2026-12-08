package dev.alejandrosaa.ppm.common.contract.operation;

public interface PatchOperation<ID, P, R> {

    R patch(ID id, P request);

}
