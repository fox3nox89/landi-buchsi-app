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
