package dev.alejandrosaa.ppm.common.contract.operation;

import dev.alejandrosaa.ppm.common.dto.delete.DeleteResponse;

public interface DeleteOperation<ID> {

    DeleteResponse delete(ID id);

}
