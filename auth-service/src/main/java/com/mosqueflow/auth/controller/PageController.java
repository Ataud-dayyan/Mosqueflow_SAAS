package com.mosqueflow.auth.controller;

import com.mosqueflow.auth.model.User;
import com.mosqueflow.auth.repository.UserRepository;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.Optional;

@Controller
public class PageController {

    private final UserRepository userRepository;

    public PageController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @GetMapping({"/", "/login"})
    public String loginPage(@RequestParam(required = false) String registered,
                            HttpSession session,
                            Model model) {
        if (session.getAttribute("loggedInUser") != null) {
            return "redirect:/dashboard";
        }
        if ("true".equals(registered)) {
            model.addAttribute("success", "Account created successfully! Please sign in.");
        }
        return "login";
    }

    @PostMapping("/login")
    public String handleLogin(@RequestParam String email,
                              @RequestParam String password,
                              HttpSession session,
                              Model model) {
        Optional<User> userOpt = userRepository.findByEmail(email);
        if (userOpt.isEmpty() || !userOpt.get().getPassword().equals(password)) {
            model.addAttribute("error", "Invalid email or password.");
            return "login";
        }
        session.setAttribute("loggedInUser", userOpt.get());
        return "redirect:/dashboard";
    }

    @GetMapping("/register")
    public String registerPage(HttpSession session) {
        if (session.getAttribute("loggedInUser") != null) {
            return "redirect:/dashboard";
        }
        return "register";
    }

    @PostMapping("/register")
    public String handleRegister(@RequestParam String fullName,
                                 @RequestParam String email,
                                 @RequestParam String password,
                                 @RequestParam(defaultValue = "MEMBER") String role,
                                 Model model) {
        if (userRepository.existsByEmail(email)) {
            model.addAttribute("error", "Email is already registered.");
            return "register";
        }
        User user = new User(fullName, email, password, role.toUpperCase());
        userRepository.save(user);
        return "redirect:/login?registered=true";
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login";
    }

    @GetMapping("/dashboard")
    public String dashboardPage(HttpSession session, Model model) {
        return renderProtectedPage("dashboard", session, model);
    }

    @GetMapping("/members")
    public String membersPage(HttpSession session, Model model) {
        return renderProtectedPage("members", session, model);
    }

    @GetMapping("/donations")
    public String donationsPage(HttpSession session, Model model) {
        return renderProtectedPage("donations", session, model);
    }

    @GetMapping("/events")
    public String eventsPage(HttpSession session, Model model) {
        return renderProtectedPage("events", session, model);
    }

    @GetMapping("/notifications")
    public String notificationsPage(HttpSession session, Model model) {
        return renderProtectedPage("notifications", session, model);
    }

    private String renderProtectedPage(String viewName, HttpSession session, Model model) {
        User user = (User) session.getAttribute("loggedInUser");
        if (user == null) {
            return "redirect:/login";
        }
        model.addAttribute("user", user);
        model.addAttribute("activePage", viewName);
        return viewName;
    }
}
