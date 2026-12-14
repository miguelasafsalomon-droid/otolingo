(async function () {
  "use strict";
  const { $, el, api, nav } = Otolingo;
  nav("aprender");
  const r = await api("ruta.php");
  $("#carga").hidden = true;
  if (!r.ok) { const a = el("p", "aviso", r.mensaje); $("#ruta").append(a); return; }

  $("#saludo").textContent = "Hola, " + r.nombre + ". " + (r.racha > 0 && r.activo_hoy ? "¡Vas muy bien hoy!" : "¿Practicamos hoy?");
  $("#barra").style.width = r.porcentaje + "%";
  $("#pct").textContent = r.porcentaje + "% del curso completado";

  r.unidades.forEach(function (u, i) {
    const sec = el("section", "unidad"); sec.setAttribute("aria-label", u.titulo);
    const cab = el("div", "unidad-cab"); cab.style.background = u.color;
    cab.innerHTML = `<span class="em" aria-hidden="true"></span><div><h2></h2><p></p></div>`;
    cab.querySelector(".em").textContent = u.emoji; cab.querySelector("h2").textContent = "Unidad " + (i + 1) + ": " + u.titulo;
    cab.querySelector("p").textContent = u.descripcion + " · " + u.palabras + " palabras con audio";
    sec.append(cab);
    const fila = el("div", "lecciones");
    u.lecciones.forEach(function (l) {
      const b = el("button", "nodo " + l.estado); b.type = "button"; b.style.setProperty("--c", u.color);
      const c = el("span", "nodo-c"); c.style.background = u.color;
      c.textContent = l.estado === "hecha" ? "✓" : (l.estado === "bloqueada" ? "🔒" : (l.tipo === "repaso" ? "↻" : "▶"));
      b.append(c, el("span", "nodo-t", l.titulo));
      const est = el("span", "estrellas"); est.textContent = l.estado === "hecha" ? (l.errores === 0 ? "★★★" : (l.errores <= 2 ? "★★☆" : "★☆☆")) : "";
      if (l.estado === "hecha") est.setAttribute("aria-label", l.errores + " errores");
      b.append(est);
      b.setAttribute("aria-label", l.titulo + ", " + l.estado);
      if (l.estado === "bloqueada") { b.disabled = false; b.setAttribute("aria-disabled", "true"); b.title = "Termina la lección anterior"; }
      b.addEventListener("click", function () { if (l.estado !== "bloqueada") location.href = "leccion.html?id=" + l.id; });
      fila.append(b);
    });
    sec.append(fila); $("#ruta").append(sec);
  });
  const actual = document.querySelector(".nodo.abierta");
  if (actual) { actual.scrollIntoView({ block: "center", behavior: "smooth" }); }
})();
