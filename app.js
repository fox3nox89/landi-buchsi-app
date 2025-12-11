// Minimal frontend behavior for the chat and list population
document.addEventListener('DOMContentLoaded', () => {
  const addSample = (id, items) => {
    const ul = document.getElementById(id);
    if (!ul) return;
    items.forEach(it => {
      const li = document.createElement('li');
      li.className = 'item-card';
      li.innerHTML = `<div class="item-title-row"><span>${it.title}</span><span class="item-meta-right">${it.meta||''}</span></div>
        <div class="item-meta">${it.chips ? it.chips.map(c=>`<span class="item-chip">${c}</span>`).join('') : ''}</div>
        <div class="item-note">${it.note||''}</div>`;
      ul.appendChild(li);
    });
  };

  addSample('spotlight-list', [{title: 'Hofbutter Swiss', meta: 'ab CHF 4.90', chips: ['Regional'], note: 'Frisch vom Hof'}]);
  addSample('new-items-list', [{title: 'Grillkohle 5kg', meta: 'CHF 9.90'}]);
  addSample('alerts-list', []);
  addSample('unavailable-items-list', []);
  addSample('top-offers-list', []);
  addSample('season-events-list', []);
  addSample('videos-list', []);

  const chatWindow = document.getElementById('chat-window');
  const form = document.getElementById('chat-form');
  const textarea = document.getElementById('chat-message');
  const modeButtons = document.querySelectorAll('.chat-mode-button');

  modeButtons.forEach(btn => {
    btn.addEventListener('click', () => {
      modeButtons.forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
      const mode = btn.dataset.mode;
      const hint = document.getElementById('chat-hint');
      if (hint) hint.innerHTML = `Modus: <strong>${mode === 'bot' ? 'Chatbot' : 'Team'}</strong>`;
    });
  });

  function appendMessage(text, cls) {
    const div = document.createElement('div');
    div.className = `chat-message ${cls}`;
    div.textContent = text;
    chatWindow.appendChild(div);
    chatWindow.scrollTop = chatWindow.scrollHeight;
  }

  if (form) {
    form.addEventListener('submit', (e) => {
      e.preventDefault();
      const txt = textarea.value.trim();
      if (!txt) return;
      appendMessage(txt, 'user');
      textarea.value = '';
      setTimeout(() => appendMessage('Danke für deine Nachricht. Wir melden uns bald!', 'bot'), 700);
    });
  }
});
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

    // Minimal frontend behavior for the chat and list population
    document.addEventListener('DOMContentLoaded', () => {
      const addSample = (id, items) => {
        const ul = document.getElementById(id);
        if (!ul) return;
        items.forEach(it => {
          const li = document.createElement('li');
          li.className = 'item-card';
          li.innerHTML = `<div class="item-title-row"><span>${it.title}</span><span class="item-meta-right">${it.meta||''}</span></div>` +
            `<div class="item-meta">${it.chips ? it.chips.map(c=>`<span class="item-chip">${c}</span>`).join('') : ''}</div>` +
            `<div class="item-note">${it.note||''}</div>`;
          ul.appendChild(li);
        });
      };

      addSample('spotlight-list', [{title: 'Hofbutter Swiss', meta: 'ab CHF 4.90', chips: ['Regional'], note: 'Frisch vom Hof'}]);
      addSample('new-items-list', [{title: 'Grillkohle 5kg', meta: 'CHF 9.90'}]);

      const chatWindow = document.getElementById('chat-window');
      const form = document.getElementById('chat-form');
      const textarea = document.getElementById('chat-message');
      const modeButtons = document.querySelectorAll('.chat-mode-button');

      modeButtons.forEach(btn => {
        btn.addEventListener('click', () => {
          modeButtons.forEach(b => b.classList.remove('active'));
          btn.classList.add('active');
          const mode = btn.dataset.mode;
          const hint = document.getElementById('chat-hint');
          if (hint) hint.innerHTML = `Modus: <strong>${mode === 'bot' ? 'Chatbot' : 'Team'}</strong>`;
        });
      });

      function appendMessage(text, cls) {
        const div = document.createElement('div');
        div.className = `chat-message ${cls}`;
        div.textContent = text;
        if (chatWindow) {
          chatWindow.appendChild(div);
          chatWindow.scrollTop = chatWindow.scrollHeight;
        }
      }

      if (form) {
        form.addEventListener('submit', (e) => {
          e.preventDefault();
          const txt = textarea.value.trim();
          if (!txt) return;
          appendMessage(txt, 'user');
          textarea.value = '';
          setTimeout(() => appendMessage('Danke für deine Nachricht. Wir melden uns bald!', 'bot'), 700);
        });
      }
    });
