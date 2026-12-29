package com.mosqueflow.member.repository;

import com.mosqueflow.member.model.Department;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DepartmentRepository extends JpaRepository<Department, Long> {
}
