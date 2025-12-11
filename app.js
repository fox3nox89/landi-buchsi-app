// --- DUMMY-DATEN (später aus Datenbank/API) ---
// Alles bewusst "Buchsi" formuliert, damit es nicht generisch wirkt.

const data = {
    spotlight: [
        {
            title: "Heute im Fokus: Holzpellets 15kg",
            note: "Wir erklären dir direkt aus Buchsi, wie du mit diesen Pellets effizient und sauber heizt.",
            tags: ["Produkt erklärt", "Heizen"],
            since: "Heute"
        }
    ],
    newItems: [
        {
            title: "Holzkohlegrill 'Buchsi Edition'",
            note: "Spezialmodell nur bei uns in Herzogenbuchsee erhältlich.",
            tags: ["Grill", "Garten"],
            since: "seit 10.12."
        },
        {
            title: "Premium-Hundefutter 20kg",
            note: "Neu im Sortiment – oft gefragt von unseren Stammkunden.",
            tags: ["Tier", "Futter"],
            since: "seit 09.12."
        }
    ],
    alerts: [
        {
            title: "Warenrückruf: Snack-Mix Hund, 1kg",
            note: "Bitte nicht mehr verfüttern. Rückgabe in der LANDI Buchsi gegen Gutschrift möglich.",
            tags: ["Rückruf", "Tier"],
            since: "Info vom 11.12."
        }
    ],
    unavailable: [
        {
            title: "11kg-Gasflaschen",
            note: "Kurzfristig im Rückstand. Nächste Lieferung voraussichtlich in KW 51. Im Chat kannst du nach dem aktuellen Stand fragen.",
            tags: ["Gas", "Rückstand"],
            since: "Update: 11.12."
        }
    ],
    topOffers: [
        {
            title: "Bier-Multipack 24x50cl",
            note: "Top-Angebot nur in Herzogenbuchsee, solange Vorrat reicht.",
            tags: ["Getränke", "Top-Angebot"],
            valid: "gültig bis 20.12."
        }
    ],
    seasonEvents: [
        {
            title: "Saisonstart Grill",
            note: "Grill-Ausstellung bei uns vor Ort, verschiedene Modelle zum Anfassen und Erklären.",
            tags: ["Saison", "Grill"],
            period: "ab März"
        },
        {
            title: "Wein-Degustation in Buchsi",
            note: "Regionale Weine, gemütliche Atmosphäre – wir freuen uns auf deinen Besuch.",
            tags: ["Event", "Degustation"],
            date: "Sa, 14.12., 10:00–15:00"
        }
    ],
    videos: [
        {
            title: "Video: Akku-Rasenmäher erklärt von unserem Team",
            note: "Kurzes Video direkt aus der LANDI Buchsi mit Tipps zur richtigen Nutzung.",
            tags: ["Video", "Garten"],
            link: "#"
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

    if (item.since) rightMeta.textContent = item.since;
    if (!item.since && type === "top" && item.valid) rightMeta.textContent = item.valid;
    if (!item.since && (type === "seasonEvents") && (item.period || item.date)) {
        rightMeta.textContent = item.period || item.date;
    }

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
        { id: "spotlight-list", items: data.spotlight, type: "spotlight" },
        { id: "new-items-list", items: data.newItems, type: "new" },
        { id: "alerts-list", items: data.alerts, type: "alerts" },
        { id: "unavailable-items-list", items: data.unavailable, type: "unavailable" },
        { id: "top-offers-list", items: data.topOffers, type: "top" },
        { id: "season-events-list", items: data.seasonEvents, type: "seasonEvents" },
        { id: "videos-list", items: data.videos, type: "video" }
    ];

    map.forEach(({ id, items, type }) => {
        const listEl = document.getElementById(id);
        if (!listEl) return;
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
        hint.innerHTML = "Modus: <strong>Chatbot</strong> – du erhältst hier direkt eine automatische Antwort mit Basisinfos.";
        contactFields.style.display = "none";
    } else {
        hint.innerHTML = "Modus: <strong>Nachricht ans LANDI Buchsi Team</strong> – wir melden uns in der Regel innerhalb eines Arbeitstages.";
        contactFields.style.display = "flex";
    }
}

function initChat() {
    const chatWindow = document.getElementById("chat-window");
    chatWindow.innerHTML = "";
    appendChatMessage(
        "Hoi! Du bist in der LANDI Herzogenbuchsee. Frag uns etwas zu Produkten, Verfügbarkeit, Events oder Angeboten.",
        "bot"
    );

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
            // Platzhalterlogik – hier später echte KI / FAQ-Anbindung
            setTimeout(() => {
                appendChatMessage(
                    "Danke für deine Frage. In der fertigen Version kann der Bot dir z.B. Öffnungszeiten, Aktionen oder bekannte Infos zur Verfügbarkeit anzeigen. Wenn du etwas Spezielles brauchst, nutze gern den Modus «Nachricht ans Team Buchsi».",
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
                "Danke für deine Nachricht an die LANDI Buchsi. Wir melden uns in der Regel innerhalb eines Arbeitstages – per Telefon oder direkt hier in der App.",
                "bot"
            );
            appendChatMeta("Hinweis: In der echten Version wird diese Nachricht an das LANDI-Team weitergeleitet (z.B. per Mail/Backend).");
        }
    });
}

// --- Init ---

document.addEventListener("DOMContentLoaded", () => {
    renderLists();
    initChat();
});
