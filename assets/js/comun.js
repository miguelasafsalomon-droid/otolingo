/* Otolingo · módulo común: API, audio de tarjetas, navegación, confeti */
window.Otolingo = (function () {
  "use strict";
  const $ = (s, el = document) => el.querySelector(s);
  const el = (tag, clase, texto) => { const e = document.createElement(tag); if (clase) e.className = clase; if (texto !== undefined) e.textContent = texto; return e; };
  const mezclar = (a) => { a = a.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };
  const unificar = (t) => t.normalize("NFC").toLowerCase().replace(/[’‘`´ʼ]/g, "'").replace(/\s+/g, " ").trim();

  // Todas las rutas son relativas a la carpeta raíz del proyecto (las páginas de /juegos usan BASE = "../")
  const BASE = document.documentElement.dataset.base || "";

  async function api(ruta, cuerpo) {
    const op = cuerpo === undefined ? { credentials: "same-origin" }
      : { method: "POST", credentials: "same-origin", headers: { "Content-Type": "application/json" }, body: JSON.stringify(cuerpo) };
    let r, j;
    try { r = await fetch(BASE + "api/" + ruta, op); j = await r.json(); }
    catch (e) { return { ok: false, mensaje: "No hay conexión con el servidor. Revisa que Apache y MySQL estén encendidos." }; }
    if (r.status === 401 && j.sesion === false && !document.body.dataset.publica) { location.href = BASE + "login.html"; }
    return j;
  }

  /* ---------- Audio de tarjetas ---------- */
  const cache = {}; let actual = null, botonActual = null;
  function detener() {
    if (actual) { actual.pause(); actual.currentTime = 0; }
    if (window.speechSynthesis) speechSynthesis.cancel();
    if (botonActual) botonActual.classList.remove("suena");
    actual = null; botonActual = null;
  }
  // t = tarjeta {audio, otomi}. Devuelve una promesa que termina cuando acaba el audio.
  function sonar(t, boton) {
    detener();
    return new Promise((fin) => {
      if (boton) { boton.classList.add("suena"); botonActual = boton; }
      const listo = () => { if (boton) boton.classList.remove("suena"); fin(); };
      const a = cache[t.audio] || (cache[t.audio] = new Audio(BASE + t.audio));
      actual = a; a.onended = listo;
      a.onerror = () => {               // si falta el archivo, se usa la voz del navegador como respaldo
        if (!window.speechSynthesis) return listo();
        const u = new SpeechSynthesisUtterance(t.otomi.replace(/'/g, "")); u.lang = "es-MX"; u.rate = 0.8; u.onend = listo; speechSynthesis.speak(u);
      };
      a.currentTime = 0;
      a.play().catch(() => { if (a.error) a.onerror(); else listo(); });
    });
  }

  /* ---------- Tarjeta visual ---------- */
  function visual(t) {
    const v = el("div", "visual"); v.setAttribute("aria-hidden", "true");
    if (t.imagen) { const i = el("img"); i.src = BASE + t.imagen; i.alt = ""; v.append(i); }
    else if (t.emoji) v.textContent = t.emoji;
    else if (t.color) { const g = el("span", "gota"); g.style.background = t.color; v.append(g); }
    return v;
  }
  /* modo: "completa" (visual+otomí+español), "otomi" (visual+otomí), "espanol" (visual+español), "visual" (solo visual) */
  function tarjeta(t, modo, alClick) {
    const b = el("button", "tarjeta"); b.type = "button"; b.dataset.id = t.id;
    b.append(visual(t));
    if (modo === "completa" || modo === "otomi") b.append(el("div", "t-otomi", t.otomi));
    if (modo === "completa" || modo === "espanol") b.append(el("div", "t-esp" + (modo === "completa" ? " peq" : ""), t.espanol));
    b.setAttribute("aria-label", modo === "visual" ? "Opción" : (modo === "espanol" ? t.espanol : t.otomi));
    if (modo !== "espanol" && modo !== "visual") {   // las tarjetas con palabra en otomí traen su botón de audio
      const v = el("span", "voz", "🔊"); v.setAttribute("role", "button"); v.setAttribute("aria-label", "Escuchar " + t.otomi);
      v.addEventListener("click", (e) => { e.stopPropagation(); sonar(t, v); });
      b.append(v);
    }
    if (alClick) b.addEventListener("click", () => alClick(t, b));
    return b;
  }

  /* ---------- Confeti ---------- */
  function confeti(n = 44) {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const cols = ["#d6336c", "#f5b301", "#0b8f7a", "#3a86ff", "#7048e8"];
    for (let i = 0; i < n; i++) {
      const c = el("i", "confeti"); c.style.background = cols[i % cols.length];
      c.style.setProperty("--x", Math.random() * innerWidth + "px"); c.style.setProperty("--dx", (Math.random() - .5) * 240 + "px");
      c.style.setProperty("--r", Math.round(Math.random() * 900) + "deg"); c.style.animationDelay = Math.random() * .5 + "s";
      c.style.animationDuration = 1.5 + Math.random() * 1.3 + "s";
      document.body.append(c); setTimeout(() => c.remove(), 3600);
    }
  }

  /* ---------- Barra de navegación ---------- */
  async function nav(activo) {
    const h = el("header", "nav");
    h.innerHTML = `<div class="nav-in"><a class="marca" href="${BASE}aprender.html"><img src="${BASE}assets/img/logo.jpg" alt="">Otolingo</a>
      <nav class="nav-links" aria-label="Principal">
        <a href="${BASE}aprender.html" data-k="aprender">Aprender</a><a href="${BASE}juegos.html" data-k="juegos">Juegos</a>
        <a href="${BASE}cultura.html" data-k="cultura">Cultura</a><a href="${BASE}perfil.html" data-k="perfil">Perfil</a></nav>
      <div class="nav-estado"><span class="chip" id="navRacha" title="Días seguidos">🔥 0</span><span class="chip" id="navXp" title="Puntos de experiencia">⭐ 0</span>
      <a class="avatar" id="navAvatar" href="${BASE}perfil.html" aria-label="Mi perfil">?</a><button class="btn-salir" id="navSalir" type="button">Salir</button></div></div><div class="banda"></div>`;
    document.body.prepend(h);
    const a = $(`[data-k="${activo}"]`, h); if (a) a.setAttribute("aria-current", "page");
    $("#navSalir", h).addEventListener("click", async () => { await api("logout.php", {}); location.href = BASE + "index.html"; });
    const yo = await api("yo.php");
    if (yo.autenticado) {
      $("#navRacha").textContent = "🔥 " + yo.racha; $("#navXp").textContent = "⭐ " + yo.xp;
      const av = $("#navAvatar");
      if (yo.foto) { av.textContent = ""; const i = el("img"); i.src = BASE + yo.foto; i.alt = ""; av.append(i); } else av.textContent = yo.nombre.charAt(0).toUpperCase();
    } else if (!document.body.dataset.publica) location.href = BASE + "login.html";
    return yo;
  }

  return { $, el, mezclar, unificar, api, sonar, detener, visual, tarjeta, confeti, nav, BASE };
})();
