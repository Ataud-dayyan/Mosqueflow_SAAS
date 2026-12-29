package com.mosqueflow.member.repository;

import com.mosqueflow.member.model.Member;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface MemberRepository extends JpaRepository<Member, Long> {
    List<Member> findByDepartmentId(Long departmentId);
}
