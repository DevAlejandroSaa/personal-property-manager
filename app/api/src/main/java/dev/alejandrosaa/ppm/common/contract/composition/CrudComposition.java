package dev.alejandrosaa.ppm.common.contract.composition;

public interface CrudComposition<F, ID, R, C, U, P> extends ReadComposition<F, ID, R>, WriteComposition<ID, C, U, P, R> {

}
