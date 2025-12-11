:root {
    --landi-green: #009640;
    --landi-yellow: #ffed00;
    --bg-light: #f5f7f5;
    --bg-panel: #ffffff;
    --border-soft: #e1e4e1;
    --text-main: #1b1c1a;
    --text-muted: #6b6f6b;
    --shadow-soft: 0 8px 20px rgba(0, 0, 0, 0.04);
    --radius-lg: 16px;
    --radius-md: 10px;
    --radius-pill: 999px;
    --transition-fast: 0.18s ease-out;
}

*,
*::before,
*::after {
    box-sizing: border-box;
}

html, body {
    margin: 0;
    padding: 0;
}

body {
    font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
    background: radial-gradient(circle at top left, #e5f6ea 0, #f5f7f5 42%, #f5f7f5 100%);
    color: var(--text-main);
}

/* Topbar */

.topbar {
    background: linear-gradient(90deg, var(--landi-green), #017b35);
    color: #ffffff;
    padding: 0.75rem 1rem;
    box-shadow: 0 2px 10px rgba(0,0,0,0.15);
    position: sticky;
    top: 0;
    z-index: 20;
}

.topbar-inner {
    max-width: 1120px;
    margin: 0 auto;
    display: flex;
    align-items: center;
    gap: 1rem;
    justify-content: space-between;
}

.brand-block {
    display: flex;
    align-items: center;
    gap: 0.7rem;
}

.brand-logo-circle {
    width: 40px;
    height: 40px;
    border-radius: 40%;
    background: var(--landi-yellow);
    color: var(--landi-green);
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: 800;
    letter-spacing: 0.02em;
    font-size: 1.1rem;
    box-shadow: 0 0 0 2px rgba(255, 255, 255, 0.45);
}

.brand-text {
    display: flex;
    flex-direction: column;
    gap: 0.1rem;
}

.brand-name {
    font-weight: 700;
    font-size: 0.98rem;
}

.brand-tagline {
    font-size: 0.78rem;
    opacity: 0.9;
}

.status-pill {
    display: inline-flex;
    align-items: center;
    gap: 0.45rem;
    font-size: 0.75rem;
    background: rgba(0, 0, 0, 0.18);
    border-radius: var(--radius-pill);
    padding: 0.25rem 0.75rem;
    backdrop-filter: blur(6px);
}

.status-dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: #9be15d;
    box-shadow: 0 0 0 4px rgba(155, 225, 93, 0.35);
}

/* Layout */

.page {
    max-width: 1120px;
    margin: 1.2rem auto 2.5rem;
    padding: 0 1rem;
}

.hero {
    background: linear-gradient(120deg, rgba(0,150,64,0.12), rgba(255,237,0,0.1));
    border-radius: var(--radius-lg);
    padding: 1.5rem 1.4rem;
    box-shadow: var(--shadow-soft);
    border: 1px solid rgba(0, 150, 64, 0.12);
    margin-bottom: 1.5rem;
}

.hero h1 {
    margin: 0 0 0.4rem;
    font-size: 1.45rem;
}

.hero p {
    margin: 0;
    color: var(--text-muted);
    font-size: 0.9rem;
    max-width: 36rem;
}

/* Panels grid */

.sections-grid {
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    gap: 1rem;
    margin-top: 1.4rem;
    margin-bottom: 1.5rem;
}

.panel {
    background: var(--bg-panel);
    border-radius: var(--radius-lg);
    padding: 1rem 1rem 0.7rem;
    box-shadow: var(--shadow-soft);
    border: 1px solid var(--border-soft);
    display: flex;
    flex-direction: column;
    min-height: 120px;
}

.panel-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 0.6rem;
    margin-bottom: 0.6rem;
}

.panel-header h2 {
    margin: 0;
    font-size: 1rem;
}

/* Badges */

.panel-badge {
    font-size: 0.7rem;
    padding: 0.2rem 0.6rem;
    border-radius: var(--radius-pill);
    border: 1px solid transparent;
    white-space: nowrap;
}

.badge-green {
    background: rgba(0,150,64,0.1);
    border-color: rgba(0,150,64,0.35);
    color: #036123;
}

.badge-red {
    background: rgba(217,48,37,0.08);
    border-color: rgba(217,48,37,0.4);
    color: #b0271b;
}

.badge-yellow {
    background: rgba(255,237,0,0.2);
    border-color: rgba(171,159,0,0.5);
    color: #6a6300;
}

.badge-orange {
    background: rgba(255,173,51,0.15);
    border-color: rgba(204,122,0,0.5);
    color: #a35a00;
}

.badge-blue {
    background: rgba(116,179,255,0.18);
    border-color: rgba(52,120,207,0.55);
    color: #24518a;
}

.badge-purple {
    background: rgba(186,140,255,0.18);
    border-color: rgba(132,83,212,0.55);
    color: #5b2a9b;
}

.badge-teal {
    background: rgba(118,214,189,0.18);
    border-color: rgba(44,147,124,0.55);
    color: #1f6e5a;
}

.badge-chat {
    background: rgba(0,0,0,0.06);
    border-color: rgba(0,0,0,0.2);
    color: #222;
}

/* Item lists */

.item-list {
    list-style: none;
    padding: 0;
    margin: 0;
    display: flex;
    flex-direction: column;
    gap: 0.5rem;
}

.item-card {
    padding: 0.55rem 0.55rem;
    border-radius: var(--radius-md);
    border: 1px solid rgba(0,0,0,0.04);
    background: #fafbf9;
    display: flex;
    flex-direction: column;
    gap: 0.15rem;
}

.item-title-row {
    display: flex;
    justify-content: space-between;
    gap: 0.45rem;
    align-items: baseline;
    font-size: 0.86rem;
    font-weight: 600;
}

.item-meta-right {
    font-size: 0.75rem;
    color: var(--text-muted);
}

.item-meta {
    display: flex;
    flex-wrap: wrap;
    gap: 0.35rem;
    font-size: 0.75rem;
    color: var(--text-muted);
    margin-top: 0.15rem;
}

.item-chip {
    padding: 0.08rem 0.5rem;
    border-radius: var(--radius-pill);
    border: 1px solid rgba(0,0,0,0.06);
    background: rgba(255,255,255,0.9);
}

.item-note {
    font-size: 0.8rem;
    color: var(--text-muted);
}

/* Chat – Fokusbereich */

.chat-panel {
    margin-top: 1.2rem;
    border: 1px solid rgba(0,150,64,0.15);
    background: linear-gradient(135deg, rgba(0,150,64,0.03), #ffffff);
}

.chat-intro-text {
    margin: 0 0 0.5rem;
    font-size: 0.86rem;
    color: var(--text-muted);
}

.chat-mode-toggle {
    display: inline-flex;
    border-radius: var(--radius-pill);
    background: #f0f2ef;
    padding: 0.15rem;
    margin-bottom: 0.6rem;
    gap: 0.15rem;
}

.chat-mode-button {
    border: none;
    background: transparent;
    border-radius: var(--radius-pill);
    padding: 0.3rem 0.9rem;
    font-size: 0.8rem;
    cursor: pointer;
    display: inline-flex;
    align-items: center;
    gap: 0.4rem;
    color: var(--text-muted);
    transition: background var(--transition-fast), color var(--transition-fast), box-shadow var(--transition-fast), transform var(--transition-fast);
}

.chat-mode-button.active {
    background: #ffffff;
    color: var(--text-main);
    box-shadow: 0 2px 6px rgba(0,0,0,0.06);
    transform: translateY(-1px);
}

.chat-wrapper {
    display: flex;
    flex-direction: column;
    gap: 0.5rem;
}

.chat-window {
    background: #f8faf7;
    border-radius: var(--radius-md);
    border: 1px solid rgba(0,0,0,0.04);
    padding: 0.7rem;
    min-height: 140px;
    max-height: 280px;
    overflow-y: auto;
    display: flex;
    flex-direction: column;
    gap: 0.35rem;
}

.chat-message {
    max-width: 85%;
    padding: 0.4rem 0.6rem;
    border-radius: 14px;
    font-size: 0.8rem;
    line-height: 1.3;
}

.chat-message.user {
    align-self: flex-end;
    background: var(--landi-green);
    color: #ffffff;
    border-bottom-right-radius: 4px;
}

.chat-message.bot {
    align-self: flex-start;
    background: #ffffff;
    border: 1px solid rgba(0,0,0,0.08);
    border-bottom-left-radius: 4px;
}

.chat-meta-line {
    font-size: 0.7rem;
    color: var(--text-muted);
    margin-top: 0.15rem;
}

.chat-form {
    margin-top: 0.4rem;
    display: flex;
    flex-direction: column;
    gap: 0.35rem;
}

.chat-form-row {
    display: flex;
    gap: 0.5rem;
}

.chat-input {
    width: 100%;
    resize: vertical;
    min-height: 60px;
    border-radius: var(--radius-md);
    border: 1px solid var(--border-soft);
    padding: 0.5rem 0.6rem;
    font-size: 0.85rem;
    font-family: inherit;
}

.chat-input:focus {
    outline: 2px solid rgba(0,150,64,0.35);
    border-color: rgba(0,150,64,0.5);
}

.chat-form-meta {
    align-items: center;
    justify-content: space-between;
    flex-wrap: wrap;
}

.contact-fields {
    display: flex;
    flex-wrap: wrap;
    gap: 0.4rem;
    flex: 1;
}

.contact-fields input {
    flex: 1 1 140px;
    border-radius: 999px;
    border: 1px solid var(--border-soft);
    padding: 0.25rem 0.6rem;
    font-size: 0.8rem;
}

.chat-submit-btn {
    border-radius: 999px;
    border: none;
    background: var(--landi-green);
    color: #ffffff;
    padding: 0.45rem 1.1rem;
    font-size: 0.85rem;
    font-weight: 600;
    cursor: pointer;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 0.3rem;
    box-shadow: 0 4px 10px rgba(0,150,64,0.35);
    white-space: nowrap;
}

.chat-submit-btn:hover {
    filter: brightness(1.05);
}

.chat-hint {
    margin: 0;
    font-size: 0.75rem;
    color: var(--text-muted);
}

/* Footer */

.footer {
    border-top: 1px solid rgba(0,0,0,0.05);
    padding: 1.2rem 1rem 1.8rem;
    background: rgba(255,255,255,0.8);
}

.footer-inner {
    max-width: 1120px;
    margin: 0 auto;
    display: flex;
    flex-direction: column;
    gap: 0.2rem;
    font-size: 0.8rem;
    color: var(--text-muted);
}

.footer-meta {
    opacity: 0.9;
}

/* Responsive */

@media (min-width: 720px) {
    .sections-grid {
        grid-template-columns: repeat(2, minmax(0, 1fr));
    }

    /* Falls du den Chat in die Grid-Struktur ziehen willst:
       #section-chat { grid-column: 1 / -1; } 
       Aktuell ist der Chat über der Grid-Sektion. */
}

@media (min-width: 980px) {
    .sections-grid {
        grid-template-columns: repeat(3, minmax(0, 1fr));
    }
}
