// app.js
const status = (text) => { document.getElementById('status').textContent = text; };
const money = (cents) => `$${(cents / 100).toFixed(2)}`;

async function buy(item) {
  try {
    const r = await msix.request('cookbook.kiosk.buy', { item, order: crypto.randomUUID() });
    status(`Paid ${money(r.total)}. Cash left: ${money(r.balance)}`);
  } catch (e) {
    status({ insufficient_funds: 'Not enough cash.', no_character: 'Choose a character first.' }[e.code] || `Error: ${e.code}`);
  }
}

async function load() {
  const { items } = await msix.request('cookbook.kiosk.list', {});
  const list = document.getElementById('items');
  for (const item of Array.isArray(items) ? items : []) {
    const button = document.createElement('button');
    button.textContent = `${item.label} ${money(item.price)}`;
    button.addEventListener('click', () => buy(item.id));
    const row = document.createElement('li');
    row.append(button);
    list.append(row);
  }
}

load().catch((e) => status(`Error: ${e.code || e.message}`));
