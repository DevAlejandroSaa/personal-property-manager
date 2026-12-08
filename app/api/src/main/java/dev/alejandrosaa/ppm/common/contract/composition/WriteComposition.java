package dev.alejandrosaa.ppm.common.contract.composition;

import dev.alejandrosaa.ppm.common.contract.operation.CreateOperation;
import dev.alejandrosaa.ppm.common.contract.operation.DeleteOperation;
import dev.alejandrosaa.ppm.common.contract.operation.PatchOperation;
import dev.alejandrosaa.ppm.common.contract.operation.UpdateOperation;

public interface WriteComposition<ID, C, U, P, R> extends CreateOperation<C, R>, UpdateOperation<ID, U, R>, PatchOperation<ID, P, R>, DeleteOperation<ID> {

}
