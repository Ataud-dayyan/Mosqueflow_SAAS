package com.mosqueflow.event.repository;

import com.mosqueflow.event.model.MosqueEvent;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface EventRepository extends JpaRepository<MosqueEvent, Long> {
    List<MosqueEvent> findAllByOrderByEventDateAsc();
}
