
document.addEventListener("DOMContentLoaded", () => {
    const area = document.getElementById("notificationArea");

    if (!area) return;

    const context = area.dataset.context || "";
    const csrfName = area.dataset.csrfName;
    const csrfToken = area.dataset.csrfToken;

    const toggle = document.getElementById("notificationToggle");
    const dropdown = document.getElementById("notificationDropdown");
    const badge = document.getElementById("notificationBadge");
    const headerCount = document.getElementById("notificationHeaderCount");
    const list = document.getElementById("notificationList");

    const api = `${context}/api/notifications`;

    function updateCount(count) {
        badge.textContent = count > 99 ? "99+" : count;
        badge.classList.toggle("hidden", count === 0);
        headerCount.textContent = `${count} غير مقروء`;
    }

    // Marks our requests as background requests: when the session has ended the server answers 401
    // (instead of the login page), and Spring does not remember them as "the page that needed a login".
    const backgroundHeaders = { "X-Requested-With": "XMLHttpRequest" };

    let refreshTimer = null;

    /** The session has ended (401): stop asking every 10 seconds. */
    function stopIfSignedOut(response) {
        if (response.status === 401 && refreshTimer !== null) {
            clearInterval(refreshTimer);
            refreshTimer = null;
        }
    }

    async function loadUnreadCount() {
        try {
            const response = await fetch(`${api}/unread-count`, { headers: backgroundHeaders });

            stopIfSignedOut(response);
            if (!response.ok) return;

            const count = await response.json();
            updateCount(count);
        } catch (error) {
            console.error("Could not load notification count:", error);
        }
    }

    async function markAsRead(id) {
        try {
            const headers = {
                "X-Requested-With": "XMLHttpRequest"
            };

            const body = new URLSearchParams();

            if (csrfName && csrfToken) {
                body.append(csrfName, csrfToken);
            }

            const response = await fetch(`${api}/${id}/read`, {
                method: "POST",
                headers,
                body
            });

            if (!response.ok) {
                console.error("Failed to mark notification as read:", response.status);
                return false;
            }

            return true;

        } catch (error) {
            console.error("Could not mark notification as read:", error);
            return false;
        }
    }

    function getNotificationUrl(notification) {

        if (notification.type === "ORDER_STATUS_CHANGED" && notification.orderId) {
            return `${context}/buyer/orders/${notification.orderId}`;
        }

        if (notification.type === "NEW_ORDER" && notification.orderId) {
            return `${context}/seller/orders/${notification.orderId}`;
        }

        if (notification.type === "OUT_OF_STOCK" && notification.productId) {
            return `${context}/seller/products/${notification.productId}/edit`;
        }

        return null;
    }

    function createNotificationElement(notification) {
        const item = document.createElement("button");

        item.type = "button";
        item.className =
            "block w-full border-b border-hk-line px-4 py-3 text-start transition hover:bg-hk-soft";

        if (!notification.read) {
            item.classList.add("bg-hk-soft");
        }

        const title = document.createElement("p");
        title.className = "text-sm font-semibold text-hk-ink";
        title.textContent = notification.title;

        const message = document.createElement("p");
        message.className = "mt-1 text-sm text-hk-text";
        message.textContent = notification.message;

        const date = document.createElement("p");
        date.className = "mt-2 text-xs text-hk-text";
        date.textContent = notification.createdAt
            ? new Date(notification.createdAt).toLocaleString()
            : "";

        item.append(title, message, date);

        item.addEventListener("click", async () => {

            // Mark as read first.
            if (!notification.read) {
                const success = await markAsRead(notification.id);

                if (!success) return;
            }

            // Find the correct page for this notification.
            const destination = getNotificationUrl(notification);

            if (destination) {
                window.location.href = destination;
            }
        });

        return item;
    }

    async function loadNotifications() {
        try {
            const response = await fetch(api, { headers: backgroundHeaders });

            stopIfSignedOut(response);
            if (!response.ok) return;

            const notifications = await response.json();

            list.replaceChildren();

            if (notifications.length === 0) {
                const empty = document.createElement("p");
                empty.className = "p-5 text-center text-sm text-hk-text";
                empty.textContent = "لا توجد إشعارات حالياً";
                list.appendChild(empty);
                return;
            }

            notifications.forEach(notification => {
                list.appendChild(createNotificationElement(notification));
            });

        } catch (error) {
            console.error("Could not load notifications:", error);
        }
    }

    toggle.addEventListener("click", async () => {
        const isHidden = dropdown.classList.contains("hidden");

        dropdown.classList.toggle("hidden");
        toggle.setAttribute("aria-expanded", String(isHidden));

        if (isHidden) {
            await loadNotifications();
            await loadUnreadCount();
        }
    });

    document.addEventListener("click", event => {
        if (!area.contains(event.target)) {
            dropdown.classList.add("hidden");
            toggle.setAttribute("aria-expanded", "false");
        }
    });

    loadUnreadCount();

    // Refresh every 10 seconds (stops after a 401, see stopIfSignedOut).
    refreshTimer = setInterval(() => {
        loadUnreadCount();

        if (!dropdown.classList.contains("hidden")) {
            loadNotifications();
        }
    }, 10000);
});
