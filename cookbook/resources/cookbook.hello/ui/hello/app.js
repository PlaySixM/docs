// app.js
const $ = (id) => document.getElementById(id);

// Lua to page: an event the resource sends with msix.ui.emit.
const stop = msix.on('cookbook.hello.count', (data) => {
  $('count').textContent = `Greetings so far: ${data.greeted}`;
});
window.addEventListener('unload', stop);

// Page to Lua: a method the resource serves with msix.ui.register_method.
$('form').addEventListener('submit', async (event) => {
  event.preventDefault();
  try {
    const r = await msix.request('cookbook.hello.greet', { name: $('name').value });
    $('answer').textContent = r.text;
  } catch (e) {
    $('answer').textContent = e.code === 'invalid_params' ? e.message : `Error: ${e.code}`;
  }
});
