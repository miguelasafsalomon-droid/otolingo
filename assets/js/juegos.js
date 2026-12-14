/* Ayudas compartidas por los juegos: vocabulario, reloj y pantalla final con ranking */
window.Juego = (function () {
  "use strict";
  const { $, el, api } = Otolingo;
  let datos = null;
  async function cargar() {
    const r = await api("palabras.php");
    if (!r.ok) throw new Error(r.mensaje);
    datos = r; return r;
  }
  // Llena un <select> con "Todas" y las unidades que tengan al menos `minimo` palabras válidas
  function llenarUnidades(sel, filtro, minimo) {
    const previa = sel.value; sel.innerHTML = ""; sel.add(new Option("Todas las unidades", "0"));
    datos.unidades.forEach((u) => { const n = datos.palabras.filter((p) => p.unidad === u.id && filtro(p)).length; if (n >= minimo) sel.add(new Option(u.titulo + " (" + n + ")", String(u.id))); });
    sel.value = [...sel.options].some((o) => o.value === previa) ? previa : "0";
  }
  const palabrasDe = (unidad, filtro) => datos.palabras.filter((p) => (+unidad === 0 || p.unidad === +unidad) && filtro(p));
  function reloj(salida) {
    let t0 = 0, id = null, seg = 0;
    return { iniciar() { this.parar(); t0 = Date.now(); seg = 0; salida.textContent = "0:00"; id = setInterval(() => { seg = Math.floor((Date.now() - t0) / 1000); salida.textContent = Math.floor(seg / 60) + ":" + String(seg % 60).padStart(2, "0"); }, 500); },
      parar() { if (id) clearInterval(id); id = null; if (t0) seg = Math.floor((Date.now() - t0) / 1000); return seg; }, get segundos() { return seg; } };
  }
  async function terminar(juego, puntos, aciertos, segundos, titulo) {
    const g = await api("juego_guardar.php", { juego, puntos, aciertos, segundos });
    const rk = await api("ranking.php?juego=" + juego);
    const d = $("#dlg"), c = $("#dlgc"); c.innerHTML = ""; c.classList.add("fin");
    c.append(el("h1", "", titulo), el("p", "", puntos + " puntos · " + Math.floor(segundos / 60) + ":" + String(segundos % 60).padStart(2, "0")));
    if (g.ok && g.xp) c.append(el("p", "", "⭐ +" + g.xp + " XP"));
    (g.logros || []).forEach((l) => c.append(el("div", "logro-nuevo", l.emoji + " Logro: " + l.titulo)));
    if (rk.ok && rk.ranking.length) { c.append(el("h3", "", "Mejores puntajes")); rk.ranking.forEach((x, i) => c.append(el("p", "", (i + 1) + ". " + x.nombre + " — " + x.puntos))); }
    const a = el("button", "btn", "JUGAR OTRA VEZ"); a.type = "button"; a.addEventListener("click", () => { d.hidden = true; c.classList.remove("fin"); document.dispatchEvent(new Event("jugar-otra")); });
    const b = el("a", "btn sec", "Todos los juegos"); b.href = "../juegos.html"; b.style.marginLeft = "10px"; c.append(a, b);
    d.hidden = false; Otolingo.confeti(40);
  }
  return { cargar, llenarUnidades, palabrasDe, reloj, terminar, get datos() { return datos; } };
})();
