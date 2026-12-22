// Small helpers shared by the pages in hosting/.

const ICONS = {
  check: '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
  lock: '<rect x="5" y="10.5" width="14" height="10" rx="3"/><path d="M8.5 10.5V8a3.5 3.5 0 017 0v2.5"/>',
  alert: '<circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.5M12 16.5v.01"/>',
  trash: '<path d="M4.5 7h15M9.5 7V5h5v2M6.5 7l1 12.5h9l1-12.5M10 11v5M14 11v5"/>',
};

/// The page language: ?lang=, else the browser's; French or English.
export function pageLanguage(texts) {
  const asked = new URLSearchParams(location.search).get('lang') || navigator.language || 'fr';
  const language = texts[asked.slice(0, 2)] ? asked.slice(0, 2) : 'en';
  document.documentElement.lang = language;
  return language;
}

/// Builds an element; [text] is set as text, never parsed as HTML.
export function el(tag, { className, text, attrs } = {}, children = []) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  for (const [key, value] of Object.entries(attrs ?? {})) node.setAttribute(key, value);
  node.append(...children);
  return node;
}

/// The round icon above a title. [error] draws it in red.
export function badge(icon, error = false) {
  const box = el('div', { className: error ? 'badge error' : 'badge', attrs: { 'aria-hidden': 'true' } });
  // Fixed markup from ICONS, no user data.
  box.innerHTML = `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${ICONS[icon]}</svg>`;
  return box;
}

/// Replaces the content of #content and names the tab after its title.
export function show(...nodes) {
  const content = document.getElementById('content');
  content.replaceChildren(...nodes);
  const title = content.querySelector('h1');
  if (title) document.title = `${title.textContent} · Matumizi`;
}

export function showMessage(icon, title, ...lines) {
  show(badge(icon, icon === 'alert'), el('h1', { text: title }), ...lines);
}
