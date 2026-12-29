package com.mosqueflow.donation.repository;

import com.mosqueflow.donation.model.Donation;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface DonationRepository extends JpaRepository<Donation, Long> {
    List<Donation> findAllByOrderByDonatedAtDesc();
}
