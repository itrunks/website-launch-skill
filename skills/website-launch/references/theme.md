# System / light / dark theme

Three modes: **system** (default, follows the OS), **light**, **dark**. The toggle cycles
system → light → dark → system. "System" is stored as *no* value, so OS changes apply live.

## 1. CSS — dark default, light via attribute or OS

```css
:root{ --bg:#0c0d10; --text:#f2f3f5; --dim:#9aa0ab; --accent:#2b6cff; /* … */ }

/* forced light */
:root[data-theme=light]{ --bg:#f6f7fb; --text:#0f1115; --dim:#555b67; --accent:#1f5bea; }
/* OS light, unless the user forced dark */
@media (prefers-color-scheme:light){
  :root:not([data-theme=dark]){ --bg:#f6f7fb; --text:#0f1115; --dim:#555b67; --accent:#1f5bea; }
}
```

Duplicate the light block in both places (or generate it). Every colour must come from a
variable — search the CSS and inline SVGs for hard-coded hex values and replace them
(`style="fill:var(--accent)"` works inside SVG).

## 2. No-flash head script (first thing in `<head>`)

```html
<script>try{var t=localStorage.getItem("theme");if(t)document.documentElement.dataset.theme=t}catch(e){}</script>
<meta name="theme-color" content="#f6f7fb" media="(prefers-color-scheme: light)">
<meta name="theme-color" content="#0c0d10" media="(prefers-color-scheme: dark)">
```

## 3. Toggle button

```html
<button class="theme-toggle" type="button" data-mode="system" aria-label="Theme: system">
  <svg class="auto" viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><path d="M12 4v16"/></svg>
  <svg class="sun"  viewBox="0 0 24 24"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/></svg>
  <svg class="moon" viewBox="0 0 24 24"><path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"/></svg>
</button>
```

```css
.theme-toggle svg{display:none}
.theme-toggle[data-mode=system] .auto,.theme-toggle[data-mode=light] .sun,.theme-toggle[data-mode=dark] .moon{display:block}
```

## 4. JS

```js
const sysLight = matchMedia('(prefers-color-scheme: light)');
const order = ['system', 'light', 'dark'];
const getMode = () => { try { return localStorage.getItem('theme') || 'system'; } catch (e) { return 'system'; } };
const applyMode = mode => {
  const forced = mode !== 'system';
  const setOn = el => { if (forced) el.dataset.theme = mode; else delete el.dataset.theme; };
  setOn(document.documentElement);
  document.querySelectorAll('iframe').forEach(f => { try { setOn(f.contentDocument.documentElement); } catch (e) {} });
  const effective = forced ? mode : (sysLight.matches ? 'light' : 'dark');
  document.querySelectorAll('meta[name="theme-color"]').forEach(m => {
    m.content = effective === 'light' ? '#f6f7fb' : '#0c0d10'; m.removeAttribute('media'); });
  document.querySelectorAll('.theme-toggle').forEach(b => {
    b.dataset.mode = mode; const l = 'Theme: ' + mode; b.setAttribute('aria-label', l); b.title = l; });
};
document.querySelectorAll('.theme-toggle').forEach(b => b.addEventListener('click', () => {
  const next = order[(order.indexOf(getMode()) + 1) % 3];
  try { next === 'system' ? localStorage.removeItem('theme') : localStorage.setItem('theme', next); } catch (e) {}
  applyMode(next);
}));
sysLight.addEventListener('change', () => applyMode(getMode()));
window.addEventListener('storage', e => { if (e.key === 'theme') applyMode(getMode()); });
applyMode(getMode());
```

## 5. Verify

- Emulate light and dark (`prefers-color-scheme`) with mode = system: colours follow.
- Click through all three modes; reload: the choice persists without a flash.
- Run a contrast check in both themes (body text ≥ 4.5:1). Light mode usually needs darker
  accent/amber/green text than dark mode. Text on a solid brand-colour button stays white.
- Mobile header: the extra button can overflow at 375px — tighten gaps or hide the wordmark.
