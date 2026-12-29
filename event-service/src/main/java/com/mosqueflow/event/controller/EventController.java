package com.mosqueflow.event.controller;

import com.mosqueflow.event.model.MosqueEvent;
import com.mosqueflow.event.repository.EventRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/events")
@CrossOrigin(origins = "*")
public class EventController {

    private final EventRepository eventRepository;

    public EventController(EventRepository eventRepository) {
        this.eventRepository = eventRepository;
    }

    @GetMapping
    public List<MosqueEvent> getAllEvents() {
        return eventRepository.findAllByOrderByEventDateAsc();
    }

    @PostMapping
    public ResponseEntity<MosqueEvent> createEvent(@RequestBody MosqueEvent event) {
        return ResponseEntity.status(HttpStatus.CREATED).body(eventRepository.save(event));
    }

    // Simple RSVP button: increments attendee count by 1
    @PostMapping("/{id}/rsvp")
    public ResponseEntity<MosqueEvent> rsvpToEvent(@PathVariable Long id) {
        return eventRepository.findById(id)
                .map(event -> {
                    event.setAttendeesCount(event.getAttendeesCount() + 1);
                    return ResponseEntity.ok(eventRepository.save(event));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteEvent(@PathVariable Long id) {
        if (!eventRepository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        eventRepository.deleteById(id);
        return ResponseEntity.ok(Map.of("message", "Event deleted"));
    }
}
