// ============================================================
// MosqueFlow API Configuration
// Each microservice runs on its own local Spring Boot port.
// ============================================================

const API = {
    AUTH: "http://localhost:8081/api/auth",
    MEMBER: "http://localhost:8082/api",
    DONATION: "http://localhost:8083/api/donations",
    EVENT: "http://localhost:8084/api/events",
    NOTIFICATION: "http://localhost:8085/api/notifications"
};

async function apiRequest(url, options = {}) {
    const response = await fetch(url, {
        headers: { "Content-Type": "application/json" },
        ...options
    });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
        throw new Error(data.error || `Request failed (${response.status})`);
    }
    return data;
}

function showToast(msg) {
    const toast = document.getElementById("toast");
    if (!toast) return;
    toast.textContent = msg;
    toast.classList.remove("hidden");
    setTimeout(() => toast.classList.add("hidden"), 3000);
}
