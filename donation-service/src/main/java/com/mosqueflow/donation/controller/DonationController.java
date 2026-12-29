package com.mosqueflow.donation.controller;

import com.mosqueflow.donation.model.Donation;
import com.mosqueflow.donation.repository.DonationRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/donations")
@CrossOrigin(origins = "*")
public class DonationController {

    private final DonationRepository donationRepository;

    public DonationController(DonationRepository donationRepository) {
        this.donationRepository = donationRepository;
    }

    @GetMapping
    public List<Donation> getAllDonations() {
        return donationRepository.findAllByOrderByDonatedAtDesc();
    }

    @PostMapping
    public ResponseEntity<Donation> createDonation(@RequestBody Donation donation) {
        if (donation.getPaymentMethod() == null || donation.getPaymentMethod().isBlank()) {
            donation.setPaymentMethod("CARD");
        }
        return ResponseEntity.status(HttpStatus.CREATED).body(donationRepository.save(donation));
    }

    @GetMapping("/summary")
    public Map<String, Object> getSummary() {
        List<Donation> all = donationRepository.findAll();
        BigDecimal total = all.stream()
                .map(Donation::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        return Map.of(
                "totalAmount", total,
                "donationCount", all.size()
        );
    }
}
