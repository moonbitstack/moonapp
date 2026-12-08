/* moonapp site behaviour: atmosphere, language, the window stage, and the small
   habits that keep a drawing from behaving like a document. */

const ROOT = document.documentElement;
const KEY_TONE = "moonapp.tone";
const KEY_ZONE = "moonapp.zone";
const KEY_LANG = "moonapp.lang";

/* ------------------------------------------------------------------ atmosphere */
function browserZone() {
  try {
    return Intl.DateTimeFormat().resolvedOptions().timeZone || "UTC";
  } catch (_) {
    return "UTC";
  }
}

function hourIn(zone) {
  try {
    const parts = new Intl.DateTimeFormat("en-GB", { hour: "numeric", hour12: false, timeZone: zone }).formatToParts(new Date());
    const hour = parts.find((p) => p.type === "hour");
    return hour ? Number(hour.value) % 24 : new Date().getHours();
  } catch (_) {
    return new Date().getHours();
  }
}

function toneOf(mode, zone) {
  if (mode === "light" || mode === "dark") return mode === "dark" ? "night" : "day";
  if (mode === "timed") {
    const hour = hourIn(zone);
    return hour >= 7 && hour < 19 ? "day" : "night";
  }
  return window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches ? "night" : "day";
}

function paintTone(mode, keep) {
  const zone = sessionStorage.getItem(KEY_ZONE) || browserZone();
  if (keep) sessionStorage.setItem(KEY_TONE, mode);
  ROOT.dataset.mode = mode;
  ROOT.dataset.tone = toneOf(mode, zone);
  document.querySelectorAll("[data-mood]").forEach((b) => {
    b.setAttribute("aria-pressed", b.dataset.mood === mode ? "true" : "false");
  });
  const words = { system: ["Auto", "随系统"], light: ["Meadow", "晴野"], dark: ["Fireflies", "萤夜"], timed: ["Timed", "定时"] };
  const label = document.getElementById("tone-label");
  if (label) {
    const pair = words[mode] || words.system;
    label.textContent = ROOT.dataset.lang === "zh" ? pair[1] : pair[0];
  }
}

/* --------------------------------------------------------------------- language */
function detectLang() {
  const held = sessionStorage.getItem(KEY_LANG);
  if (held === "zh" || held === "en") return held;
  const first = String((navigator.languages && navigator.languages[0]) || navigator.language || "").toLowerCase();
  if (first.startsWith("zh")) return "zh";
  return "en";
}

function paintLang(lang, keep) {
  if (keep) sessionStorage.setItem(KEY_LANG, lang);
  ROOT.dataset.lang = lang;
  ROOT.lang = lang === "zh" ? "zh-CN" : "en";
  document.querySelectorAll("[data-en]").forEach((el) => {
    const value = lang === "zh" ? el.dataset.zh : el.dataset.en;
    if (value != null) el.innerHTML = value;
  });
  document.querySelectorAll("[data-en-placeholder]").forEach((el) => {
    el.placeholder = lang === "zh" ? el.dataset.zhPlaceholder : el.dataset.enPlaceholder;
  });
  document.querySelectorAll("[data-en-title]").forEach((el) => {
    el.title = lang === "zh" ? el.dataset.zhTitle : el.dataset.enTitle;
  });
  document.querySelectorAll("[data-en-aria]").forEach((el) => {
    el.setAttribute("aria-label", lang === "zh" ? el.dataset.zhAria : el.dataset.enAria);
  });
  const toggle = document.getElementById("lang-toggle");
  if (toggle) toggle.textContent = lang === "zh" ? "EN" : "中文";
  paintTone(ROOT.dataset.mode || "system", false);
}

/* ------------------------------------------------------- the scrollbar / bough */
const bough = document.querySelector(".bough");
const lift = document.getElementById("lift");
function markScroll() {
  const top = window.scrollY <= 2;
  ROOT.classList.toggle("at-head", top);
  if (bough) bough.classList.toggle("is-loose", !top);
  if (lift) lift.classList.toggle("is-shown", window.scrollY > 520);
}

if (lift) {
  lift.addEventListener("click", (event) => {
    event.preventDefault();
    window.scrollTo({ top: 0, behavior: "smooth" });
  });
}

/* ------------------------------------------------------------------ the stage */
async function openStage() {
  const win = document.getElementById("stage-window");
  if (!win) return;
  const log = document.getElementById("stage-log");
  const ime = document.getElementById("stage-ime");
  const caption = document.getElementById("stage-caption");
  const tiles = document.querySelector(".win-tiles");
  const cross = document.querySelector(".win-cross");
  const pupilL = document.querySelector(".pupil-l");
  const pupilR = document.querySelector(".pupil-r");
  const glyph = document.querySelector(".win-glyph");

  let host = win.dataset.host || "win32";
  let dpi = Number(win.dataset.dpi || 144);
  let lx = 400;
  let ly = 250;
  let vk = 0;
  let mods = 0;

  let engine = null;
  try {
    engine = await import(new URL("./engine/moonapp.js", document.baseURI).href);
  } catch (_) {
    if (log) log.textContent = "The window is drawn, but its numbers are not compiled in this checkout.\nRun the Docs workflow, or moon build --target js src/examples/browser.";
    return;
  }

  const hexes = (list) => list.map((c) => c);
  let painter = null;

  function paint(reading) {
    if (log) {
      log.textContent = [
        `host    ${reading.host}`,
        `scale   ${reading.scale}x at ${dpi} dpi`,
        `frame   ${reading.physW} x ${reading.physH} px`,
        `point   (${Math.round(lx)}, ${Math.round(ly)}) -> (${reading.physX}, ${reading.physY})`,
        `key     ${reading.key} [vk ${reading.keyCode}] ${reading.mods}`,
        `surf    ${reading.surfKey}`,
        `bridge  ${reading.bridged} events`,
        `text    ${reading.imeEcho}`,
        `pixel   ${reading.sample}`,
      ].join("\n");
    }
    if (caption) caption.textContent = `${reading.physW} × ${reading.physH} px · ${reading.scale}×`;
    if (cross) {
      cross.setAttribute("transform", `translate(${(lx / 800) * 528 + 56}, ${(ly / 500) * 306 + 62})`);
    }
    if (pupilL && pupilR) {
      // larger expressive eyes allow slightly wider pupil travel without clipping
      const dx = Math.max(-1, Math.min(1, (lx - 400) / 400)) * 1.8;
      const dy = Math.max(-1, Math.min(1, (ly - 250) / 250)) * 1.3;
      const shift = `translate(${dx.toFixed(2)} ${dy.toFixed(2)})`;
      pupilL.setAttribute("transform", shift);
      pupilR.setAttribute("transform", shift);
    }
  }

  function refresh() {
    const raw = engine.bridge_probe(host, dpi, lx, ly, ime ? ime.value : "", vk, mods);
    const reading = JSON.parse(raw);
    paint(reading);
    if (glyph && ime) glyph.textContent = ime.value.slice(0, 12);
  }

  if (tiles) {
    try {
      const frame = JSON.parse(engine.frame_tiles());
      const ns = "http://www.w3.org/2000/svg";
      const cols = frame.cols;
      const rows = frame.rows;
      const cell = 528 / cols;
      const step = 306 / rows;
      tiles.textContent = "";
      for (let index = 0; index < cols * rows; index += 1) {
        const [r, g, b] = frame.rgb.slice(index * 3, index * 3 + 3);
        const rect = document.createElementNS(ns, "rect");
        rect.setAttribute("x", (56 + (index % cols) * cell).toFixed(2));
        rect.setAttribute("y", (62 + Math.floor(index / cols) * step).toFixed(2));
        rect.setAttribute("width", (cell + 0.5).toFixed(2));
        rect.setAttribute("height", (step + 0.5).toFixed(2));
        rect.setAttribute("fill", `rgb(${r},${g},${b})`);
        tiles.appendChild(rect);
      }
    } catch (_) {
      painter = null;
    }
  }

  win.addEventListener("pointermove", (event) => {
    const box = win.getBoundingClientRect();
    lx = Math.max(0, Math.min(800, ((event.clientX - box.left) / box.width) * 800));
    ly = Math.max(0, Math.min(500, ((event.clientY - box.top) / box.height) * 500));
    win.classList.add("is-probing");
    refresh();
  });
  win.addEventListener("pointerleave", () => win.classList.remove("is-probing"));

  win.addEventListener("keydown", (event) => {
    if (event.key === "Tab") return;
    const table = {
      KeyA: 65, KeyB: 66, KeyC: 67, KeyD: 68, KeyE: 69, KeyF: 70, KeyG: 71, KeyH: 72, KeyI: 73,
      KeyJ: 74, KeyK: 75, KeyL: 76, KeyM: 77, KeyN: 78, KeyO: 79, KeyP: 80, KeyQ: 81, KeyR: 82,
      KeyS: 83, KeyT: 84, KeyU: 85, KeyV: 86, KeyW: 87, KeyX: 88, KeyY: 89, KeyZ: 90,
      Digit0: 48, Digit1: 49, Digit2: 50, Digit3: 51, Digit4: 52, Digit5: 53, Digit6: 54,
      Digit7: 55, Digit8: 56, Digit9: 57, Escape: 27, Enter: 13, Space: 32, Tab: 9,
      Backspace: 8, Delete: 46, ArrowLeft: 37, ArrowUp: 38, ArrowRight: 39, ArrowDown: 40,
      ShiftLeft: 160, ShiftRight: 161, ControlLeft: 162, AltLeft: 164, MetaLeft: 91,
    };
    vk = table[event.code] || 0;
    mods = (event.shiftKey ? 1 : 0) | (event.ctrlKey ? 2 : 0) | (event.altKey ? 4 : 0) | (event.metaKey ? 8 : 0);
    refresh();
  });

  document.querySelectorAll("[data-step]").forEach((step) => {
    step.addEventListener("click", () => {
      document.querySelectorAll("[data-step]").forEach((other) => other.setAttribute("aria-selected", "false"));
      step.setAttribute("aria-selected", "true");
      host = step.dataset.step;
      dpi = Number(step.dataset.dpi);
      win.dataset.host = host;
      win.dataset.dpi = String(dpi);
      refresh();
    });
  });

  if (ime) ime.addEventListener("input", refresh);
  refresh();
}

/* ------------------------------------------------------------------ the cat */
function pickBreed() {
  try {
    const q = new URLSearchParams(window.location.search).get("cat");
    if (q && /^(black|calico|orange|mainecoon|ragdoll)$/.test(q)) return q;
  } catch (_) {}
  const r = Math.random();
  if (r < 0.20) return "calico";
  if (r < 0.40) return "orange";
  if (r < 0.45) return "mainecoon";
  if (r < 0.50) return "ragdoll";
  return "black";
}

function wireCat() {
  const cat = document.querySelector(".cat");
  if (cat) cat.dataset.breed = pickBreed();
  const eyes = document.querySelector(".cat-eyes");
  if (!eyes) return;
  if (window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;

  // A cat blinks when it wants to; a fixed interval reads as a machine. Each
  // blink is scheduled from the last one, between two and seven seconds apart.
  const blink = () => {
    eyes.classList.add("is-shut");
    window.setTimeout(() => eyes.classList.remove("is-shut"), 120);
    window.setTimeout(blink, 1800 + Math.random() * 5200);
  };
  window.setTimeout(blink, 1200 + Math.random() * 2600);
}

/* --------------------------------------------------------------- the API filter */
function wireFilter() {
  const field = document.getElementById("specimen-filter");
  if (!field) return;
  field.addEventListener("input", () => {
    const query = field.value.trim().toLowerCase();
    document.querySelectorAll("[data-specimen]").forEach((sheet) => {
      let shown = 0;
      sheet.querySelectorAll("[data-decl]").forEach((row) => {
        const hit = !query || row.textContent.toLowerCase().includes(query);
        row.hidden = !hit;
        if (hit) shown += 1;
      });
      sheet.hidden = shown === 0;
    });
  });
}

/* ------------------------------------------------------------- the reading rail */
function wireRail() {
  const links = [...document.querySelectorAll("nav.rake a[href^='#']")];
  if (!links.length) return;
  const targets = links.map((a) => document.getElementById(a.getAttribute("href").slice(1))).filter(Boolean);
  const seen = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        links.forEach((a) => a.setAttribute("aria-current", a.getAttribute("href") === "#" + entry.target.id ? "true" : "false"));
      });
    },
    { rootMargin: "-18% 0px -70% 0px" }
  );
  targets.forEach((t) => seen.observe(t));
}

/* ------------------------------------------------------------ page furniture */
document.addEventListener("DOMContentLoaded", () => {
  const zone = document.getElementById("zone");
  if (zone) {
    const now = sessionStorage.getItem(KEY_ZONE) || browserZone();
    const list = [now, "UTC", "Asia/Shanghai", "Asia/Tokyo", "Europe/London", "America/New_York"].filter((v, i, a) => v && a.indexOf(v) === i);
    zone.innerHTML = list.map((z) => `<option value="${z}">${z}</option>`).join("");
    zone.value = now;
    zone.addEventListener("change", () => {
      sessionStorage.setItem(KEY_ZONE, zone.value);
      paintTone(ROOT.dataset.mode || "system", false);
    });
  }

  const opener = document.getElementById("tone-open");
  const drawer = document.getElementById("tone-drawer");
  if (opener && drawer) {
    opener.addEventListener("click", (event) => {
      event.stopPropagation();
      const open = drawer.classList.toggle("is-open");
      opener.setAttribute("aria-expanded", String(open));
    });
    document.addEventListener("click", (event) => {
      if (!drawer.contains(event.target) && event.target !== opener) {
        drawer.classList.remove("is-open");
        opener.setAttribute("aria-expanded", "false");
      }
    });
    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape") {
        drawer.classList.remove("is-open");
        opener.setAttribute("aria-expanded", "false");
      }
    });
  }

  document.querySelectorAll("[data-mood]").forEach((b) => b.addEventListener("click", () => paintTone(b.dataset.mood, true)));
  const toggle = document.getElementById("lang-toggle");
  if (toggle) toggle.addEventListener("click", () => paintLang(ROOT.dataset.lang === "zh" ? "en" : "zh", true));

  document.querySelectorAll("[data-copy]").forEach((button) => {
    button.addEventListener("click", async () => {
      const source = document.querySelector(button.dataset.copy);
      if (!source) return;
      try {
        await navigator.clipboard.writeText(source.textContent.trim());
        const was = button.textContent;
        button.textContent = ROOT.dataset.lang === "zh" ? "已复制" : "Copied";
        setTimeout(() => { button.textContent = was; }, 1400);
      } catch (_) {}
    });
  });

  if (window.matchMedia) {
    window.matchMedia("(prefers-color-scheme: dark)").addEventListener("change", () => {
      if ((ROOT.dataset.mode || "system") === "system") paintTone("system", false);
    });
  }

  wireFilter();
  wireCat();
  wireRail();
  openStage();
  paintLang(detectLang(), false);
  paintTone(sessionStorage.getItem(KEY_TONE) || "system", false);
});

/* A drawing does not get dragged around, and Ctrl+A does not paint the whole page
   blue. Inside a code slip it selects that slip, which is what a reader wants. */
document.addEventListener("dragstart", (event) => {
  if (!(event.target && event.target.closest && event.target.closest("[draggable='true']"))) event.preventDefault();
});

document.addEventListener("keydown", (event) => {
  if (!(event.ctrlKey || event.metaKey) || event.altKey || event.shiftKey) return;
  if (String(event.key).toLowerCase() !== "a") return;
  const field = event.target;
  if (field && (field.tagName === "INPUT" || field.tagName === "TEXTAREA" || field.isContentEditable)) return;
  const slot = window.getSelection && window.getSelection();
  const at = slot && slot.anchorNode ? (slot.anchorNode.nodeType === 1 ? slot.anchorNode : slot.anchorNode.parentElement) : null;
  const slip = at && at.closest ? at.closest("pre") : null;
  if (slip && slot && !slot.isCollapsed) {
    event.preventDefault();
    const range = document.createRange();
    range.selectNodeContents(slip);
    slot.removeAllRanges();
    slot.addRange(range);
    return;
  }
  event.preventDefault();
});

const params = new URLSearchParams(location.search);
const toneParam = params.get("tone") || params.get("theme");
if (toneParam) sessionStorage.setItem(KEY_TONE, toneParam);
if (params.get("lang")) sessionStorage.setItem(KEY_LANG, params.get("lang"));
ROOT.dataset.mode = sessionStorage.getItem(KEY_TONE) || "system";
ROOT.dataset.tone = toneOf(ROOT.dataset.mode, sessionStorage.getItem(KEY_ZONE) || browserZone());
ROOT.dataset.lang = sessionStorage.getItem(KEY_LANG) || detectLang();
ROOT.lang = ROOT.dataset.lang === "zh" ? "zh-CN" : "en";
window.addEventListener("scroll", markScroll, { passive: true });
markScroll();
