package dev.alejandrosaa.ppm.common.contract.operation;

import dev.alejandrosaa.ppm.common.dto.find.FindByRequest;

public interface FindByOperation<ID, R> {

    R findBy(FindByRequest request);

}
