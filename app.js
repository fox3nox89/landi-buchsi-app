// --- DUMMY-DATEN (später aus Datenbank/API) ---

const data = {
    newItems: [
        {
            title: "Holzkohlegrill 'Buchsi Edition'",
            note: "Limitierte Aktion für Herzogenbuchsee.",
            tags: ["Grill", "Garten"],
            since: "seit 10.12."
        },
        {
            title: "Premium-Hundefutter 20kg",
            note: "Neu im Sortiment, ideal für aktive Hunde.",
            tags: ["Tier", "Futter"],
            since: "seit 09.12."
        }
    ],
    unavailable: [
        {
            title: "11kg-Gasflaschen",
            note: "Kurzfristig im Rückstand, Lieferung erwartet in KW 51.",
            tags: ["Gas", "Rückstand"],
            since: "Update: 11.12."
        }
    ],
    topOffers: [
        {
            title: "Bier-Multipack 24x50cl",
            note: "Top-Angebot – nur in Buchsi, solange Vorrat.",
            tags: ["Getränke", "Top-Angebot"],
            valid: "gültig bis 20.12."
        }
    ],
    priceChanges: [
        {
            title: "Holzpellets 15kg",
            note: "Preis gesenkt aufgrund besserer Einkaufskonditionen.",
            oldPrice: "7.90",
            newPrice: "6.50",
            tags: ["Heizen", "Pellets"]
        }
    ],
    seasonItems: [
        {
            title: "Saisonstart Grill",
            note: "Ausstellung mit verschiedenen Gas- und Holzkohlegrills.",
            tags: ["Saison", "Grill"],
            period: "ab März"
        },
        {
            title: "Pools & Zubehör",
            note: "Vorauswahl für den Sommer – frühzeitige Reservation möglich.",
            tags: ["Sommer", "Pool"],
            period: "ab April"
        }
    ],
    videos: [
        {
            title: "Vorstellung: Akku-Rasenmäher",
            note: "Kurzes Video mit Tipps direkt aus der Landi Buchsi.",
            tags: ["Video", "Garten"],
            link: "#"
        }
    ],
    events: [
        {
            title: "Wein-Degustation",
            note: "Regionale Weine, kleine Häppchen, unverbindlich.",
            date: "Sa, 14.12., 10:00–15:00",
            tags: ["Event", "Degustation"]
        }
    ]
};

// --- DOM-Helfer ---

function createItemCard(item, type) {
    const li = document.createElement("li");
    li.className = "item-card";

    const titleRow = document.createElement("div");
    titleRow.className = "item-title-row";

    const title = document.createElement("span");
    title.textContent = item.title;
    titleRow.appendChild(title);

    const rightMeta = document.createElement("span");
    rightMeta.className = "item-meta-right";
    rightMeta.style.fontSize = "0.75rem";
    rightMeta.style.color = "#6b6f6b";

    if (type === "new" && item.since) rightMeta.textContent = item.since;
    if (type === "unavailable" && item.since) rightMeta.textContent = item.since;
    if (type === "top" && item.valid) rightMeta.textContent = item.valid;
    if (type === "season" && item.period) rightMeta.textContent = item.period;
    if (type === "event" && item.date) rightMeta.textContent = item.date;

    if (rightMeta.textContent) titleRow.appendChild(rightMeta);

    li.appendChild(titleRow);

    if (item.note) {
        const note = document.createElement("div");
        note.className = "item-note";
        note.textContent = item.note;
        li.appendChild(note);
    }

    const meta = document.createElement("div");
    meta.className = "item-meta";

    if (Array.isArray(item.tags)) {
        item.tags.forEach(tag => {
            const chip = document.createElement("span");
            chip.className = "item-chip";
            chip.textContent = tag;
            meta.appendChild(chip);
        });
    }

    if (type === "price" && item.oldPrice && item.newPrice) {
        const priceChip = document.createElement("span");
        priceChip.className = "item-chip";
        priceChip.textContent = `von CHF ${item.oldPrice} auf CHF ${item.newPrice}`;
        meta.appendChild(priceChip);
    }

    if (type === "video" && item.link) {
        const link = document.createElement("a");
        link.href = item.link;
        link.className = "item-chip";
        link.textContent = "Video ansehen";
        link.target = "_blank";
        meta.appendChild(link);
    }

    if (meta.childNodes.length > 0) {
        li.appendChild(meta);
    }

    return li;
}

function renderLists() {
    const map = [
        { id: "new-items-list", items: data.newItems, type: "new" },
        { id: "unavailable-items-list", items: data.unavailable, type: "unavailable" },
        { id: "top-offers-list", items: data.topOffers, type: "top" },
        { id: "price-changes-list", items: data.priceChanges, type: "price" },
        { id: "season-items-list", items: data.seasonItems, type: "season" },
        { id: "videos-list", items: data.videos, type: "video" },
        { id: "events-list", items: data.events, type: "event" }
    ];

    map.forEach(({ id, items, type }) => {
        const listEl = document.getElementById(id);
        listEl.innerHTML = "";
        if (!items || items.length === 0) {
            const empty = document.createElement("li");
            empty.className = "item-note";
            empty.textContent = "Aktuell keine Einträge.";
            listEl.appendChild(empty);
            return;
        }
        items.forEach(item => listEl.appendChild(createItemCard(item, type)));
    });
}

// --- Chat-Logik ---

let currentChatMode = "bot"; // "bot" oder "team"

function appendChatMessage(text, sender = "user") {
    const chatWindow = document.getElementById("chat-window");
    const msg = document.createElement("div");
    msg.className = `chat-message ${sender}`;
    msg.textContent = text;
    chatWindow.appendChild(msg);
    chatWindow.scrollTop = chatWindow.scrollHeight;
}

function appendChatMeta(text) {
    const chatWindow = document.getElementById("chat-window");
    const meta = document.createElement("div");
    meta.className = "chat-meta-line";
    meta.textContent = text;
    chatWindow.appendChild(meta);
    chatWindow.scrollTop = chatWindow.scrollHeight;
}

function setChatMode(mode) {
    currentChatMode = mode;

    document
        .querySelectorAll(".chat-mode-button")
        .forEach(btn => btn.classList.toggle("active", btn.dataset.mode === mode));

    const hint = document.getElementById("chat-hint");
    const contactFields = document.getElementById("contact-fields");

    if (mode === "bot") {
        hint.innerHTML = "Modus: <strong>Chatbot</strong> – du erhältst hier direkt eine automatische Antwort.";
        contactFields.style.display = "none";
    } else {
        hint.innerHTML = "Modus: <strong>Nachricht ans LANDI Team</strong> – wir melden uns in der Regel innerhalb eines Arbeitstages.";
        contactFields.style.display = "flex";
    }
}

function initChat() {
    const chatWindow = document.getElementById("chat-window");
    chatWindow.innerHTML = "";
    appendChatMessage("Hoi! Wie können wir dir in der LANDI Herzogenbuchsee helfen?", "bot");

    const modeButtons = document.querySelectorAll(".chat-mode-button");
    modeButtons.forEach(btn => {
        btn.addEventListener("click", () => setChatMode(btn.dataset.mode));
    });

    setChatMode("bot");

    const form = document.getElementById("chat-form");
    form.addEventListener("submit", (e) => {
        e.preventDefault();
        const messageInput = document.getElementById("chat-message");
        const nameInput = document.getElementById("customer-name");
        const phoneInput = document.getElementById("customer-phone");

        const text = messageInput.value.trim();
        if (!text) return;

        appendChatMessage(text, "user");
        messageInput.value = "";

        if (currentChatMode === "bot") {
            // Platzhalterlogik – später echte KI / FAQ-Anbindung
            setTimeout(() => {
                appendChatMessage(
                    "Danke für deine Frage. In dieser Demo-Antwort kann der Bot später z.B. Öffnungszeiten, Verfügbarkeiten oder Aktionen beantworten.",
                    "bot"
                );
            }, 400);
        } else {
            // Nachricht ans Team – hier später per fetch() an Backend schicken
            const payload = {
                message: text,
                name: nameInput.value.trim(),
                phone: phoneInput.value.trim(),
                createdAt: new Date().toISOString()
            };

            console.log("Nachricht ans Team (später an Backend senden):", payload);

            appendChatMessage(
                "Danke für deine Nachricht. Wir melden uns in der Regel innerhalb eines Arbeitstages.",
                "bot"
            );
            appendChatMeta("Hinweis: In der echten Version wird diese Nachricht an das LANDI-Team gesendet.");
        }
    });
}

// --- Init ---

document.addEventListener("DOMContentLoaded", () => {
    renderLists();
    initChat();
});
