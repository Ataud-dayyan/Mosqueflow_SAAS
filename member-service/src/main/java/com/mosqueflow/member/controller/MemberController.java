package com.mosqueflow.member.controller;

import com.mosqueflow.member.model.Department;
import com.mosqueflow.member.model.Member;
import com.mosqueflow.member.repository.DepartmentRepository;
import com.mosqueflow.member.repository.MemberRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class MemberController {

    private final MemberRepository memberRepository;
    private final DepartmentRepository departmentRepository;

    public MemberController(MemberRepository memberRepository, DepartmentRepository departmentRepository) {
        this.memberRepository = memberRepository;
        this.departmentRepository = departmentRepository;
    }

    // ---- MEMBERS ----

    @GetMapping("/members")
    public List<Member> getAllMembers(@RequestParam(required = false) Long departmentId) {
        if (departmentId != null) {
            return memberRepository.findByDepartmentId(departmentId);
        }
        return memberRepository.findAll();
    }

    @PostMapping("/members")
    public ResponseEntity<Member> createMember(@RequestBody Map<String, Object> body) {
        Member member = new Member();
        member.setFullName((String) body.get("fullName"));
        member.setEmail((String) body.get("email"));
        member.setPhone((String) body.getOrDefault("phone", ""));
        member.setAddress((String) body.getOrDefault("address", ""));
        member.setStatus((String) body.getOrDefault("status", "ACTIVE"));

        if (body.get("departmentId") != null && !body.get("departmentId").toString().isBlank()) {
            Long deptId = Long.valueOf(body.get("departmentId").toString());
            departmentRepository.findById(deptId).ifPresent(member::setDepartment);
        }

        return ResponseEntity.status(HttpStatus.CREATED).body(memberRepository.save(member));
    }

    @DeleteMapping("/members/{id}")
    public ResponseEntity<?> deleteMember(@PathVariable Long id) {
        if (!memberRepository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        memberRepository.deleteById(id);
        return ResponseEntity.ok(Map.of("message", "Member deleted"));
    }

    // ---- DEPARTMENTS ----

    @GetMapping("/departments")
    public List<Department> getAllDepartments() {
        return departmentRepository.findAll();
    }

    @PostMapping("/departments")
    public ResponseEntity<Department> createDepartment(@RequestBody Department department) {
        return ResponseEntity.status(HttpStatus.CREATED).body(departmentRepository.save(department));
    }
}
