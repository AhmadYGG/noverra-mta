'use strict';

const MAX_MSGS = 50;
const chatBox = document.getElementById('chat-box');

window.addChatMessage = (text, r, g, b) => {
  const el = document.createElement('div');
  el.className = 'msg';
  el.style.color = `rgb(${r||255},${g||255},${b||255})`;
  el.textContent = text;
  chatBox.appendChild(el);
  while (chatBox.children.length > MAX_MSGS) chatBox.removeChild(chatBox.firstChild);
  chatBox.scrollTop = chatBox.scrollHeight;
};
