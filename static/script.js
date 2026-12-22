const log = document.getElementById('log');    
const input = document.getElementById('q');     
const form = document.getElementById('f');      

function addMessage(text, who) {
  const bubble = document.createElement('div');
  bubble.className = 'msg ' + who;
  bubble.textContent = text;
  log.appendChild(bubble);
  log.scrollTop = log.scrollHeight;   
  return bubble;
}


function makeSuggestionButton(box, question) {
  const button = document.createElement('button');
  button.type = 'button';
  button.textContent = question;
  button.onclick = function () {
    ask(question);                    
  };
  box.appendChild(button);
}

function showSuggestions(list) {
  if (!list || list.length === 0) {
    return;                           
  }
  const box = document.createElement('div');
  box.className = 'chips';
  for (let i = 0; i < list.length; i++) {
    makeSuggestionButton(box, list[i].question);
  }
  log.appendChild(box);
  log.scrollTop = log.scrollHeight;
}

async function ask(text) {
  const oldBoxes = document.querySelectorAll('.chips');
  for (let i = 0; i < oldBoxes.length; i++) {
    oldBoxes[i].remove();
  }

  addMessage(text, 'me');
  const waiting = addMessage('Looking for an answer...', 'bot typing');

  try {
    const response = await fetch('/chat', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ message: text })
    });
    const data = await response.json();

    waiting.className = 'msg bot';
    waiting.textContent = data.reply;
    showSuggestions(data.suggestions);
  } catch (error) {
    waiting.className = 'msg bot';
    waiting.textContent = 'Could not reach the help desk. Check your connection and try again.';
  }
}

form.addEventListener('submit', function (event) {
  event.preventDefault();             
  const text = input.value.trim();
  if (text === '') {
    return;                           
  }
  input.value = '';
  ask(text);
});

ask('Hello');
