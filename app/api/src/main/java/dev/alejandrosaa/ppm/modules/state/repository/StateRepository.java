package dev.alejandrosaa.ppm.modules.state.repository;

import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import dev.alejandrosaa.ppm.modules.state.entity.State;

public interface StateRepository extends JpaRepository<State, UUID> {

}
