// ============================================================
// MosqueFlow SaaS Frontend Logic
// ============================================================

let currentUser = JSON.parse(localStorage.getItem("mosqueflow_user") || "null");

window.addEventListener("DOMContentLoaded", () => {
    if (currentUser) {
        enterApp();
    }
});

// ---- AUTHENTICATION ----

function switchAuthTab(tab) {
    document.getElementById("login-form").classList.toggle("hidden", tab !== "login");
    document.getElementById("register-form").classList.toggle("hidden", tab !== "register");
    document.getElementById("tab-login").classList.toggle("active", tab === "login");
    document.getElementById("tab-register").classList.toggle("active", tab === "register");
    document.getElementById("auth-message").classList.add("hidden");
}

async function handleLogin(e) {
    e.preventDefault();
    const email = document.getElementById("login-email").value;
    const password = document.getElementById("login-password").value;

    try {
        const user = await apiRequest(`${API.AUTH}/login`, {
            method: "POST",
            body: JSON.stringify({ email, password })
        });
        currentUser = user;
        localStorage.setItem("mosqueflow_user", JSON.stringify(user));
        enterApp();
    } catch (err) {
        showAuthMessage(err.message + " (Make sure auth-service is running on port 8081)", "error");
    }
}

async function handleRegister(e) {
    e.preventDefault();
    const payload = {
        fullName: document.getElementById("reg-name").value,
        email: document.getElementById("reg-email").value,
        password: document.getElementById("reg-password").value,
        role: document.getElementById("reg-role").value
    };

    try {
        await apiRequest(`${API.AUTH}/register`, {
            method: "POST",
            body: JSON.stringify(payload)
        });
        showAuthMessage("Account created! You can now sign in.", "success");
        switchAuthTab("login");
        document.getElementById("login-email").value = payload.email;
    } catch (err) {
        showAuthMessage(err.message, "error");
    }
}

function handleLogout() {
    localStorage.removeItem("mosqueflow_user");
    currentUser = null;
    document.getElementById("app-screen").classList.add("hidden");
    document.getElementById("auth-screen").classList.remove("hidden");
}

function enterApp() {
    document.getElementById("auth-screen").classList.add("hidden");
    document.getElementById("app-screen").classList.remove("hidden");
    document.getElementById("current-user-name").textContent = currentUser.fullName;
    document.getElementById("current-user-role").textContent = currentUser.role;
    loadAllData();
}

function showAuthMessage(msg, type) {
    const el = document.getElementById("auth-message");
    el.textContent = msg;
    el.className = `alert ${type}`;
}

function showToast(msg) {
    const toast = document.getElementById("toast");
    toast.textContent = msg;
    toast.classList.remove("hidden");
    setTimeout(() => toast.classList.add("hidden"), 3000);
}

// ---- NAVIGATION ----

function showSection(name, btn) {
    document.querySelectorAll(".page-section").forEach(s => s.classList.add("hidden"));
    document.getElementById(`section-${name}`).classList.remove("hidden");
    document.querySelectorAll(".nav-item").forEach(n => n.classList.remove("active"));
    if (btn) btn.classList.add("active");
}

// ---- LOAD ALL DATA & CHECK MICROSERVICES ----

async function loadAllData() {
    checkService("svc-auth", `${API.AUTH}/users`);
    await Promise.all([
        loadDepartments(),
        loadMembers(),
        loadDonations(),
        loadEvents(),
        loadNotifications()
    ]);
}

async function checkService(elementId, url) {
    const el = document.getElementById(elementId);
    try {
        await fetch(url);
        el.className = "pill online";
    } catch {
        el.className = "pill offline";
    }
}

// ---- MEMBERS & DEPARTMENTS (Port 8082) ----

async function loadDepartments() {
    try {
        const depts = await apiRequest(`${API.MEMBER}/departments`);
        document.getElementById("svc-member").className = "pill online";

        const memDept = document.getElementById("mem-dept");
        const filterDept = document.getElementById("filter-dept");

        memDept.innerHTML = `<option value="">-- Select Department --</option>` +
            depts.map(d => `<option value="${d.id}">${d.name}</option>`).join("");

        const currentFilter = filterDept.value;
        filterDept.innerHTML = `<option value="">All Departments</option>` +
            depts.map(d => `<option value="${d.id}">${d.name}</option>`).join("");
        filterDept.value = currentFilter;
    } catch {
        document.getElementById("svc-member").className = "pill offline";
    }
}

async function loadMembers() {
    try {
        const deptId = document.getElementById("filter-dept").value;
        const url = deptId ? `${API.MEMBER}/members?departmentId=${deptId}` : `${API.MEMBER}/members`;
        const members = await apiRequest(url);
        document.getElementById("stat-members").textContent = members.length;

        const tbody = document.getElementById("members-table-body");
        tbody.innerHTML = members.map(m => `
            <tr>
                <td><strong>${m.fullName}</strong></td>
                <td>${m.email}</td>
                <td>${m.phone || "-"}</td>
                <td><span class="badge">${m.department ? m.department.name : "Unassigned"}</span></td>
                <td>${m.status}</td>
                <td><button class="btn btn-danger" onclick="deleteMember(${m.id})">Delete</button></td>
            </tr>
        `).join("");
    } catch {
        document.getElementById("svc-member").className = "pill offline";
    }
}

async function handleAddMember(e) {
    e.preventDefault();
    const payload = {
        fullName: document.getElementById("mem-name").value,
        email: document.getElementById("mem-email").value,
        phone: document.getElementById("mem-phone").value,
        departmentId: document.getElementById("mem-dept").value || null
    };
    try {
        await apiRequest(`${API.MEMBER}/members`, { method: "POST", body: JSON.stringify(payload) });
        e.target.reset();
        showToast("Member added!");
        loadMembers();
    } catch (err) {
        showToast("Error: " + err.message);
    }
}

async function deleteMember(id) {
    try {
        await apiRequest(`${API.MEMBER}/members/${id}`, { method: "DELETE" });
        showToast("Member removed");
        loadMembers();
    } catch (err) {
        showToast("Error: " + err.message);
    }
}

async function handleAddDepartment(e) {
    e.preventDefault();
    const payload = {
        name: document.getElementById("dept-name").value,
        leadName: document.getElementById("dept-lead").value,
        description: document.getElementById("dept-desc").value
    };
    try {
        await apiRequest(`${API.MEMBER}/departments`, { method: "POST", body: JSON.stringify(payload) });
        e.target.reset();
        showToast("Department created!");
        loadDepartments();
    } catch (err) {
        showToast("Error: " + err.message);
    }
}

// ---- DONATIONS (Port 8083) ----

async function loadDonations() {
    try {
        const [donations, summary] = await Promise.all([
            apiRequest(API.DONATION),
            apiRequest(`${API.DONATION}/summary`)
        ]);
        document.getElementById("svc-donation").className = "pill online";
        document.getElementById("stat-donations").textContent = `$${Number(summary.totalAmount || 0).toFixed(2)}`;
        document.getElementById("stat-donation-count").textContent = `${summary.donationCount || 0} contributions`;

        const tbody = document.getElementById("donations-table-body");
        tbody.innerHTML = donations.map(d => `
            <tr>
                <td><strong>${d.donorName}</strong><br><small class="muted">${d.note || ""}</small></td>
                <td><span class="badge">${d.category}</span></td>
                <td><strong>$${Number(d.amount).toFixed(2)}</strong></td>
                <td>${d.paymentMethod}</td>
            </tr>
        `).join("");
    } catch {
        document.getElementById("svc-donation").className = "pill offline";
    }
}

async function handleAddDonation(e) {
    e.preventDefault();
    const payload = {
        donorName: document.getElementById("don-name").value,
        donorEmail: document.getElementById("don-email").value,
        amount: parseFloat(document.getElementById("don-amount").value),
        category: document.getElementById("don-category").value,
        paymentMethod: document.getElementById("don-method").value,
        note: document.getElementById("don-note").value
    };
    try {
        await apiRequest(API.DONATION, { method: "POST", body: JSON.stringify(payload) });
        e.target.reset();
        showToast("JazakAllahu Khayran! Donation recorded.");
        loadDonations();
    } catch (err) {
        showToast("Error: " + err.message);
    }
}

// ---- EVENTS (Port 8084) ----

async function loadEvents() {
    try {
        const events = await apiRequest(API.EVENT);
        document.getElementById("svc-event").className = "pill online";
        document.getElementById("stat-events").textContent = events.length;

        const grid = document.getElementById("events-grid");
        grid.innerHTML = events.map(ev => `
            <div class="event-card">
                <div class="card-header-row">
                    <span class="badge">${ev.departmentName || "General"}</span>
                    <button class="btn btn-danger" onclick="deleteEvent(${ev.id})">Delete</button>
                </div>
                <h3>${ev.title}</h3>
                <p class="muted">${ev.description || ""}</p>
                <div class="event-meta">📅 ${ev.eventDate} at ${ev.eventTime}</div>
                <div class="event-meta">📍 ${ev.location}</div>
                <div class="event-footer">
                    <span>👥 <strong>${ev.attendeesCount}</strong> attending</span>
                    <button class="btn btn-primary btn-sm" onclick="rsvpEvent(${ev.id})">+ RSVP</button>
                </div>
            </div>
        `).join("");
    } catch {
        document.getElementById("svc-event").className = "pill offline";
    }
}

async function handleAddEvent(e) {
    e.preventDefault();
    const payload = {
        title: document.getElementById("evt-title").value,
        eventDate: document.getElementById("evt-date").value,
        eventTime: document.getElementById("evt-time").value,
        location: document.getElementById("evt-location").value,
        departmentName: document.getElementById("evt-dept").value || "General",
        description: document.getElementById("evt-desc").value
    };
    try {
        await apiRequest(API.EVENT, { method: "POST", body: JSON.stringify(payload) });
        e.target.reset();
        showToast("Event published!");
        loadEvents();
    } catch (err) {
        showToast("Error: " + err.message);
    }
}

async function rsvpEvent(id) {
    try {
        await apiRequest(`${API.EVENT}/${id}/rsvp`, { method: "POST" });
        showToast("RSVP confirmed!");
        loadEvents();
    } catch (err) {
        showToast("Error: " + err.message);
    }
}

async function deleteEvent(id) {
    try {
        await apiRequest(`${API.EVENT}/${id}`, { method: "DELETE" });
        showToast("Event deleted");
        loadEvents();
    } catch (err) {
        showToast("Error: " + err.message);
    }
}

// ---- NOTIFICATIONS (Port 8085) ----

async function loadNotifications() {
    try {
        const list = await apiRequest(API.NOTIFICATION);
        document.getElementById("svc-notification").className = "pill online";
        const unreadCount = list.filter(n => !n.read).length;
        document.getElementById("stat-notifications").textContent = unreadCount;

        const container = document.getElementById("notifications-list");
        container.innerHTML = list.map(n => `
            <div class="notif-item ${n.read ? "" : "unread"}">
                <div class="notif-header">
                    <strong>${n.title}</strong>
                    <span class="badge">${n.type}</span>
                </div>
                <p class="muted">${n.message}</p>
                ${!n.read ? `<button class="btn btn-outline btn-sm" style="margin-top:0.5rem" onclick="markRead(${n.id})">Mark as Read</button>` : ""}
            </div>
        `).join("");
    } catch {
        document.getElementById("svc-notification").className = "pill offline";
    }
}

async function handleAddNotification(e) {
    e.preventDefault();
    const payload = {
        title: document.getElementById("notif-title").value,
        type: document.getElementById("notif-type").value,
        message: document.getElementById("notif-message").value
    };
    try {
        await apiRequest(API.NOTIFICATION, { method: "POST", body: JSON.stringify(payload) });
        e.target.reset();
        showToast("Announcement posted!");
        loadNotifications();
    } catch (err) {
        showToast("Error: " + err.message);
    }
}

async function markRead(id) {
    try {
        await apiRequest(`${API.NOTIFICATION}/${id}/read`, { method: "PUT" });
        loadNotifications();
    } catch (err) {
        showToast("Error: " + err.message);
    }
}
