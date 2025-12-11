// ===============================
// DATEN – später ersetzbar durch API/Firebase/Supabase
// ===============================

const data = {
    spotlight: [
        {
            title: "Holzpellets 15kg – heute im Fokus",
            note: "Wir zeigen dir, wie du mit diesen Pellets effizient und sauber heizt. Unser Team beratet dich gern.",
            tags: ["Produkt erklärt", "Heizen"],
            since: "Heute"
        }
    ],

    newItems: [
        {
            title: "Holzkohlegrill 'Buchsi Edition'",
            note: "Nur bei uns in der LANDI Buchsi – limitierte Serie.",
            tags: ["Grill", "Garten"],
            since: "seit 10.12."
        },
        {
            title: "Premium-Hundefutter 20kg",
            note: "Neu im Sortiment. Besonders beliebt bei aktiven Hunden.",
            tags: ["Tier", "Futter"],
            since: "seit 09.12."
        }
    ],

    alerts: [
        {
            title: "Warenrückruf: Snack-Mix Hund (1kg)",
            note: "Bitte nicht mehr verfüttern. Rückgabe in der LANDI Buchsi möglich.",
            tags: ["Rückruf", "Tier"],
            since: "11.12."
        }
    ],

    unavailable: [
        {
            title: "11kg-Gasflaschen",
            note: "Kurzfristig im Rückstand. Nächste Lieferung erwartet in KW 51.",
            tags: ["Gas", "Rückstand"],
            since: "Update: 11.12."
        }
    ],

    topOffers: [
        {
            title: "Bier-Multipack 24 × 50cl",
            note: "Top-Angebot – exklusiv in Buchsi. Solange Vorrat.",
            tags: ["Getränke", "Top"],
            valid: "bis 20.12."
        }
    ],

    seasonEvents: [
        {
            title: "Saisonstart Grill",
            note: "Neue Modelle und Ausstellung direkt bei uns im Laden.",
            tags: ["Grill", "Saison"],
            period: "ab März"
        },
        {
            title: "Wein-Degustation",
            note: "Regionale Weine – gemütliches Event in der LANDI Buchsi.",
            tags: ["Event", "Degustation"],
            date: "Sa, 14.12., 10–15 Uhr"
        }
    ],

    videos: [
        {
            title: "Video: Akku-Rasenmäher erklärt",
            note: "Tipps & Tricks direkt aus der LANDI Buchsi.",
            tags: ["Video", "Garten"],
            link: "#"
        }
    ]
};

// ===============================
// HELFER – UI Rendering
// ===============================

function createItemCard(item, type) {
    const li = document.createElement("li");
    li.className = "item-card";

    // Titelzeile
    const titleRow = document.createElement("div");
    titleRow.className = "item-title-row";

    const title = document.createElement("span");
    title.textContent = item.title;
    titleRow.appendChild(title);

    const right = document.createElement("span");
    right.className = "item-meta-right";
    right.textContent =
        item.since ||
        item.valid ||
        item.period ||
        item.date ||
        "";

    if (right.textContent.trim() !== "") {
        titleRow.appendChild(right);
    }

    li.appendChild(titleRow);

    // Beschreibung
    if (item.note) {
        const note = document.createElement("div");
        note.className = "item-note";
        note.textContent = item.note;
        li.appendChild(note);
    }

    // Tags
    const meta = document.createElement("div");
    meta.className = "item-meta";

    if (item.tags) {
        item.tags.forEach(tag => {
            const chip = document.createElement("span");
            chip.className = "item-chip";
            chip.textContent = tag;
            meta.appendChild(chip);
        });
    }

    // Video-Link
    if (item.link) {
        const link = document.createElement("a");
        link.href = item.link;
        link.target = "_blank";
        link.className = "item-chip";
        link.textContent = "Video ansehen";
        meta.appendChild(link);
    }

    if (meta.childNodes.length > 0) {
        li.appendChild(meta);
    }

    return li;
}

function renderLists() {
    const mapping = [
        { id: "spotlight-list", items: data.spotlight },
        { id: "new-items-list", items: data.newItems },
        { id: "alerts-list", items: data.alerts },
        { id: "unavailable-items-list", items: data.unavailable },
        { id: "top-offers-list", items: data.topOffers },
        { id: "season-events-list", items: data.seasonEvents },
        { id: "videos-list", items: data.videos }
    ];

    mapping.forEach(({ id, items }) => {
        const list = document.getElementById(id);
        if (!list) return;

        list.innerHTML = "";

        if (!items || items.length === 0) {
            const empty = document.createElement("li");
            empty.className = "item-note";
            empty.textContent = "Aktuell keine Einträge.";
            list.appendChild(empty);
            return;
        }

        items.forEach(item => list.appendChild(createItemCard(item)));
    });
}

// ===============================
// CHAT – Modusverwaltung
// ===============================

let chatMode = "bot"; // "bot" oder "team"

function setChatMode(mode) {
    chatMode = mode;

    document.querySelectorAll(".chat-mode-button").forEach(btn => {
        btn.classList.toggle("active", btn.dataset.mode === mode);
    });

    const hint = document.getElementById("chat-hint");
    const contactFields = document.getElementById("contact-fields");

    if (mode === "bot") {
        hint.innerHTML = "Modus: <strong>Chatbot</strong> – schnelle automatische Antwort.";
        contactFields.style.display = "none";
    } else {
        hint.innerHTML = "Modus: <strong>Team Buchsi</strong> – wir antworten innerhalb eines Arbeitstages.";
        contactFields.style.display = "flex";
    }
}

function appendChatMessage(text, sender = "bot") {
    const win = document.getElementById("chat-window");

    const msg = document.createElement("div");
    msg.className = `chat-message ${sender}`;
    msg.textContent = text;

    win.appendChild(msg);
    win.scrollTop = win.scrollHeight;
}

// ===============================
// CHAT – Initialisierung
// ===============================

function initChat() {
    appendChatMessage("Hoi! Du bisch i dr LANDI Buchsi 👋 Frag mi öppis – i probier dir z’helfe.", "bot");

    // Modus Buttons
    document.querySelectorAll(".chat-mode-button").forEach(btn => {
        btn.addEventListener("click", () => setChatMode(btn.dataset.mode));
    });

    setChatMode("bot");

    // Form
    const form = document.getElementById("chat-form");

    form.addEventListener("submit", e => {
        e.preventDefault();

        const msgEl = document.getElementById("chat-message");
        const text = msgEl.value.trim();
        if (!text) return;

        appendChatMessage(text, "user");
        msgEl.value = "";

        if (chatMode === "bot") {
            setTimeout(() => {
                appendChatMessage(
                    "Ich ha di verstande 👍 In dr fertige Version chan ich dir Verfüegbarkeite, Öffnigszeite oder Infos direkt us em Lade azeige. Für öppis Genaus bruched n Team, gäge mir e Nachricht im zweite Modus.",
                    "bot"
                );
            }, 350);
        } 
        else {
            const payload = {
                message: text,
                name: document.getElementById("customer-name").value.trim(),
                phone: document.getElementById("customer-phone").value.trim(),
                createdAt: new Date().toISOString()
            };

            console.log("Nachricht ans Team – später an Backend senden:", payload);

            appendChatMessage(
                "Merci! Dini Nachricht isch bi üs i dr LANDI Buchsi aacho. Mir meldet üs normalerwiis innerhalb vom nächste Arbeitstag.",
                "bot"
            );
        }
    });
}

// ===============================
// INIT
// ===============================

document.addEventListener("DOMContentLoaded", () => {
    renderLists();
    initChat();
});
