package dev.alejandrosaa.ppm.common.contract.composition;

import dev.alejandrosaa.ppm.common.contract.operation.FilterOperation;
import dev.alejandrosaa.ppm.common.contract.operation.FindByOperation;

public interface ReadComposition<F, ID, R> extends FilterOperation<F, R>, FindByOperation<ID, R> {

}
