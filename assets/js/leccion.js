/* Reproductor de lecciones: estudio de tarjetas → ejercicios → resultado */
(async function () {
  "use strict";
  const { $, el, mezclar, unificar, api, sonar, detener, visual, tarjeta, confeti } = Otolingo;
  const VIDAS = 5, ESPECIALES = ["ä", "ë", "ï", "ö", "ü", "ñ", "'"];
  const id = +new URLSearchParams(location.search).get("id");
  const cuerpo = $("#cuerpo"), btn = $("#btn"), pie = $("#pie"), fb = $("#fb");

  const r = await api("leccion.php?id=" + id);
  if (!r.ok) { cuerpo.innerHTML = ""; cuerpo.append(el("p", "aviso", r.mensaje), el("p", "", ""));
    const a = el("a", "btn", "Volver a la ruta"); a.href = "aprender.html"; cuerpo.append(a); pie.hidden = true; return; }

  const T = r.tarjetas, lec = r.leccion, ejercicios = r.ejercicios;
  let fase = "estudio", paso = 0, vidas = VIDAS, errores = 0, comprobado = false, inicio = Date.now();
  const respuestas = [], ev = { alComprobar: null };
  const tar = (i) => T[i];
  const sinMarcas = (t) => unificar(t).normalize("NFD").replace(/[\u0300-\u036f]/g, "");

  function pintarVidas() { $("#vidas").textContent = vidas > 0 ? "❤️ " + vidas : "💔 0"; }
  function progreso(n) { $("#relleno").style.width = Math.round(n / ejercicios.length * 100) + "%"; }
  function pieNeutro() { pie.className = "lec-pie"; fb.textContent = ""; }

  /* ===== Fase 1: estudio de tarjetas nuevas (cada una con su audio) ===== */
  function estudio() {
    fase = "estudio"; cuerpo.innerHTML = ""; pieNeutro(); $("#relleno").style.width = "0";
    cuerpo.append(el("p", "lec-sub", lec.unidad + " · " + lec.titulo), el("h1", "", lec.tipo === "repaso" ? "Repasa estas palabras antes de empezar" : "Palabras nuevas"));
    cuerpo.append(el("p", "", "Toca una tarjeta para escucharla. Practica en voz alta."));
    const g = el("div", "grid-t");
    r.estudio.forEach((i) => g.append(tarjeta(tar(i), "completa", (t, b) => sonar(t, b.querySelector(".voz")))));
    cuerpo.append(g);
    const todas = el("button", "btn sec", "🔊 Escuchar todas"); todas.type = "button"; todas.style.marginTop = "18px";
    todas.addEventListener("click", async () => { for (const i of r.estudio) { const b = g.querySelector(`[data-id="${i}"] .voz`); await sonar(tar(i), b); await new Promise((s) => setTimeout(s, 250)); } });
    cuerpo.append(todas);
    const sint = r.estudio.some((i) => tar(i).audio_tipo === "sintetico");
    if (sint) cuerpo.append(el("p", "aviso-audio", "Nota: algunas palabras usan una voz sintética provisional; su pronunciación es aproximada."));
    btn.disabled = false; btn.className = "btn"; btn.textContent = "EMPEZAR";
  }

  /* ===== Fase 2: ejercicios ===== */
  function ejercicio(n) {
    fase = "ejercicio"; paso = n; comprobado = false; cuerpo.innerHTML = ""; pieNeutro(); detener(); progreso(n);
    const e = ejercicios[n]; btn.disabled = true; btn.className = "btn"; btn.textContent = "COMPROBAR";
    cuerpo.append(el("p", "lec-sub", e.tipo === "parejas" ? "Une las parejas" : e.tipo === "escribir" || e.tipo === "dictado" ? "Escribe en otomí" : (e.tipo === "escuchar" ? "Escucha" : "Nueva palabra")));
    cuerpo.append(el("h1", "", e.pregunta));
    ({ elegir_otomi: eElegir, elegir_espanol: eElegir, escuchar: eElegir, parejas: eParejas, escribir: eEscribir, dictado: eEscribir })[e.tipo](e);
  }

  function marcar(ok, correcta, extra) {
    comprobado = true;
    pie.className = "lec-pie " + (ok ? "ok" : "mal");
    fb.innerHTML = ""; const t = el("div"); t.append(el("span", "", ok ? "¡Muy bien! 🎉" : "Casi…"));
    if (!ok && correcta) t.append(el("small", "", "Respuesta correcta: " + correcta));
    if (ok && extra) t.append(el("small", "", extra));
    fb.append(t);
    if (!ok) { vidas--; errores++; pintarVidas(); }
    btn.textContent = "CONTINUAR"; btn.className = "btn" + (ok ? "" : " mal"); btn.disabled = false;
    if (!ok && vidas <= 0) { btn.textContent = "VER RESULTADO"; }
  }
  function responder(e, texto) { respuestas.push({ id_ejercicio: e.id, respuesta: String(texto) }); }

  // elegir_otomi / elegir_espanol / escuchar
  function eElegir(e) {
    const correcta = tar(e.respuesta); let elegida = null;
    if (e.tipo !== "elegir_otomi") {
      const palabra = el("div", "palabra-grande"); const bt = el("button", "altavoz", "🔊"); bt.type = "button"; bt.setAttribute("aria-label", "Escuchar la palabra");
      bt.addEventListener("click", () => sonar(correcta, bt)); palabra.append(bt);
      if (e.tipo === "elegir_espanol") palabra.append(el("strong", "", correcta.otomi));
      cuerpo.append(palabra); setTimeout(() => !comprobado && sonar(correcta, bt), 250);
    }
    const modo = e.tipo === "elegir_otomi" ? "completa" : (e.tipo === "elegir_espanol" ? "espanol" : "visual");
    const g = el("div", "opciones");
    e.opciones.forEach((i) => {
      const t = tar(i);
      const b = tarjeta(t, e.tipo === "elegir_otomi" ? "otomi" : modo, (tt, bb) => {
        if (comprobado) return;
        g.querySelectorAll(".tarjeta").forEach((x) => x.classList.remove("sel")); bb.classList.add("sel"); elegida = tt; btn.disabled = false;
        if (e.tipo === "elegir_otomi") sonar(tt, bb.querySelector(".voz"));   // al elegir se oye esa tarjeta
      });
      g.append(b);
    });
    cuerpo.append(g);
    ev.alComprobar = () => {
      const ok = elegida.id === correcta.id; responder(e, elegida.id);
      g.querySelectorAll(".tarjeta").forEach((b) => { b.classList.add("fija"); if (+b.dataset.id === correcta.id) b.classList.replace("sel", "ok") || b.classList.add("ok"); else if (+b.dataset.id === elegida.id) b.classList.replace("sel", "mal"); });
      marcar(ok, correcta.otomi + " = " + correcta.espanol, correcta.otomi + " = " + correcta.espanol);
      sonar(correcta);                                                          // siempre se escucha la respuesta correcta
    };
  }

  // parejas
  function eParejas(e) {
    const cartas = e.opciones.map(tar); let selO = null, selE = null, hechas = 0, fallos = 0, bloqueo = false;
    const izq = el("div", "col"), der = el("div", "col");
    mezclar(cartas).forEach((t) => {
      const b = el("button", "pareja", t.otomi); b.type = "button"; b.dataset.id = t.id;
      const v = el("span", "", "🔊"); b.append(v); b.addEventListener("click", () => elegir("o", t, b)); izq.append(b);
    });
    mezclar(cartas).forEach((t) => {
      const b = el("button", "pareja"); b.type = "button"; b.dataset.id = t.id; b.append(visual(t), el("span", "", t.espanol));
      b.addEventListener("click", () => elegir("e", t, b)); der.append(b);
    });
    const g = el("div", "parejas"); g.append(izq, der); cuerpo.append(g);
    function elegir(lado, t, b) {
      if (bloqueo || b.classList.contains("hecha")) return;
      if (lado === "o") { sonar(t); (selO && selO.b.classList.remove("sel")); selO = { t, b }; b.classList.add("sel"); }
      else { (selE && selE.b.classList.remove("sel")); selE = { t, b }; b.classList.add("sel"); }
      if (!selO || !selE) return;
      if (selO.t.id === selE.t.id) {
        [selO.b, selE.b].forEach((x) => { x.classList.remove("sel"); x.classList.add("hecha"); }); hechas++; selO = selE = null;
        if (hechas === cartas.length) { responder(e, "errores:" + fallos); marcar(fallos === 0, "", "Todas las parejas"); }
      } else {
        fallos++; bloqueo = true; const a = selO.b, c = selE.b; a.classList.add("fallo"); c.classList.add("fallo");
        setTimeout(() => { [a, c].forEach((x) => x.classList.remove("fallo", "sel")); selO = selE = null; bloqueo = false; }, 450);
      }
    }
    ev.alComprobar = null;      // las parejas se comprueban solas al unir la última
  }

  // escribir / dictado
  function eEscribir(e) {
    const t = tar(e.respuesta);
    if (e.tipo === "dictado") {
      const bt = el("button", "altavoz", "🔊"); bt.type = "button"; bt.setAttribute("aria-label", "Escuchar la palabra"); bt.addEventListener("click", () => sonar(t, bt));
      cuerpo.append(bt); setTimeout(() => sonar(t, bt), 250);
    } else {
      const c = el("div", "tarjeta fija"); c.style.maxWidth = "220px"; c.append(visual(t), el("div", "t-esp", t.espanol)); cuerpo.append(c);
    }
    const inp = el("input", "entrada"); inp.type = "text"; inp.autocomplete = "off"; inp.autocapitalize = "off"; inp.spellcheck = false; inp.placeholder = "Escribe aquí…"; inp.setAttribute("aria-label", "Tu respuesta");
    const teclas = el("div", "teclas");
    ESPECIALES.forEach((ch) => { const b = el("button", "", ch); b.type = "button"; b.setAttribute("aria-label", "Insertar " + ch);
      b.addEventListener("click", () => { const s = inp.selectionStart; inp.setRangeText(ch, s, inp.selectionEnd, "end"); inp.focus(); btn.disabled = !inp.value.trim(); }); teclas.append(b); });
    cuerpo.append(inp, teclas); inp.focus();
    inp.addEventListener("input", () => { if (!comprobado) btn.disabled = !inp.value.trim(); });
    ev.alComprobar = () => {
      const valida = [t.otomi].concat(e.variantes || []).some((v) => sinMarcas(v) === sinMarcas(inp.value));
      responder(e, inp.value.trim()); inp.disabled = true;
      marcar(valida, t.otomi, valida && sinMarcas(t.otomi) !== unificar(inp.value) ? "Se escribe: " + t.otomi : "");
      sonar(t);
    };
  }

  /* ===== Control del botón y teclado ===== */
  btn.addEventListener("click", () => {
    if (fase === "estudio") return ejercicio(0);
    if (!comprobado) { if (ev.alComprobar) ev.alComprobar(); return; }
    avanzar();
  });
  document.addEventListener("keydown", (k) => { if (k.key === "Enter" && !btn.disabled) { k.preventDefault(); btn.click(); } });

  function avanzar() {
    if (!comprobado) return;
    if (vidas <= 0) return sinVidas();
    if (paso + 1 >= ejercicios.length) return terminar();
    ejercicio(paso + 1);
  }

  /* ===== Fin ===== */
  function dialogo(html) { const d = $("#dlgc"); d.innerHTML = ""; d.append(html); $("#dlg").hidden = false; }
  function sinVidas() {
    const c = el("div", "fin"); const i = el("img"); i.src = "assets/img/capibara.png"; i.alt = "";
    c.append(i, el("h1", "", "Te quedaste sin vidas 💔"), el("p", "", "No pasa nada: repasa las palabras e inténtalo de nuevo."));
    const a = el("button", "btn", "INTENTAR DE NUEVO"); a.type = "button"; a.addEventListener("click", () => location.reload());
    const b = el("a", "btn sec", "Volver a la ruta"); b.href = "aprender.html"; b.style.marginLeft = "10px"; c.append(a, b); dialogo(c);
  }
  async function terminar() {
    progreso(ejercicios.length); pie.hidden = true; cuerpo.innerHTML = ""; cuerpo.append(el("p", "vacio", "Guardando tu progreso…"));
    const seg = Math.round((Date.now() - inicio) / 1000);
    let res = await api("completar_leccion.php", { id_leccion: id, segundos: seg, respuestas });
    cuerpo.innerHTML = "";
    const c = el("div", "fin"); const i = el("img"); i.src = "assets/img/capibara.png"; i.alt = "";
    if (!res.ok) {
      c.append(i, el("h1", "", "No se pudo guardar"), el("p", "aviso", res.mensaje));
      const a = el("a", "btn", "Volver a la ruta"); a.href = "aprender.html"; c.append(a); cuerpo.append(c); return;
    }
    c.append(i, el("h1", "", errores === 0 ? "¡Lección perfecta!" : "¡Lección completada!"));
    const d = el("div", "fin-datos");
    [["xp", "+" + res.xp, "XP ganados"], ["rc", "🔥 " + res.racha, res.nuevo_dia ? "¡racha de hoy!" : "días de racha"], ["pr", Math.round((ejercicios.length - errores) * 100 / ejercicios.length) + "%", "de aciertos"]]
      .forEach(([k, n, t]) => { const x = el("div", "dato " + k); x.append(el("b", "", n), document.createTextNode(t)); d.append(x); });
    c.append(d);
    (res.logros || []).forEach((l) => c.append(el("div", "logro-nuevo", l.emoji + " Logro: " + l.titulo)));
    const a = el("a", "btn", "CONTINUAR"); a.href = "aprender.html"; a.style.display = "block"; a.style.maxWidth = "320px"; a.style.margin = "22px auto 0"; c.append(a);
    cuerpo.append(c); confeti(60);
  }

  $("#salir").addEventListener("click", () => {
    const c = el("div"); c.append(el("h2", "", "¿Salir de la lección?"), el("p", "", "Perderás el avance de esta lección."));
    const a = el("button", "btn", "SEGUIR AQUÍ"); a.type = "button"; a.addEventListener("click", () => { $("#dlg").hidden = true; });
    const b = el("a", "btn sec", "Salir"); b.href = "aprender.html"; b.style.marginLeft = "10px"; c.append(a, b); dialogo(c);
  });
  addEventListener("pagehide", detener);

  pintarVidas(); estudio();
})();
