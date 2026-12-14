(async function () {
  "use strict";
  const { $, el, api, nav } = Otolingo;
  const PAISES = ["México","Argentina","Bolivia","Chile","Colombia","Costa Rica","Cuba","Ecuador","El Salvador","España","Estados Unidos","Guatemala","Honduras","Nicaragua","Panamá","Paraguay","Perú","Puerto Rico","República Dominicana","Uruguay","Venezuela","Otro"];
  const NIVELES = ["", "Desde cero", "Algunas palabras", "Frases sencillas", "Converso un poco", "Fluidez"];
  PAISES.forEach((p) => $("#ePais").add(new Option(p, p)));
  nav("perfil");

  let d = null;
  const fecha = (s) => new Date(s + "T12:00:00").toLocaleDateString("es-MX", { day: "numeric", month: "long", year: "numeric" });

  function foto(u) {
    const b = $("#foto"); b.innerHTML = "";
    if (u.foto) { const i = el("img"); i.src = u.foto + "?v=" + Date.now(); i.alt = "Tu foto de perfil"; b.append(i); } else b.textContent = u.nombre.charAt(0).toUpperCase();
  }
  function pintar() {
    const u = d.usuario; $("#nombre").textContent = u.nombre;
    $("#datos").textContent = u.email + " · " + u.pais + " · Nivel: " + NIVELES[u.nivel] + " · En Otolingo desde " + fecha(u.desde);
    foto(u);
    $("#sRacha").textContent = d.racha; $("#sXp").textContent = d.xp; $("#sPal").textContent = d.palabras_vistas; $("#sPre").textContent = d.precision === null ? "–" : d.precision + "%";
    const un = $("#unidades"); un.innerHTML = "";
    const tot = el("p", "", "Curso completado: " + Math.round(d.porcentaje) + "%  ·  Mejor racha: " + d.mejor_racha + " días"); tot.style.fontWeight = "800"; un.append(tot);
    d.unidades.forEach((x) => {
      const f = el("div", "u-fila"); const t = el("span", "", x.emoji + " " + x.titulo); t.style.minWidth = "150px"; t.style.fontWeight = "700";
      const b = el("div", "barra-prog"); const i = el("i"); i.style.width = (x.hechas * 100 / x.total) + "%"; i.style.background = x.color; b.append(i);
      f.append(t, b, el("small", "", x.hechas + "/" + x.total)); un.append(f);
    });
    const lg = $("#logros"); lg.innerHTML = "";
    d.logros.forEach((l) => { const c = el("div", "logro" + (l.fecha ? "" : " no")); c.append(el("span", "e", l.emoji));
      const t = el("div"); t.append(el("b", "", l.titulo), el("small", "", l.fecha ? "Conseguido el " + fecha(l.fecha) : l.descripcion)); c.append(t); lg.append(c); });
    const j = $("#juegos"); j.innerHTML = "";
    if (!d.juegos.length) j.append(el("p", "vacio", "Aún no has jugado. ¡Prueba el memorama con sonido!"));
    const nom = { memorama: "🃏 Memorama", sopa: "🔤 Sopa de letras", escucha: "🔊 Escucha y elige" };
    d.juegos.forEach((x) => j.append(el("p", "", nom[x.juego] + ": " + x.partidas + " partidas · mejor puntaje " + x.mejor)));
  }

  const r = await api("perfil.php"); $("#carga").hidden = true;
  if (!r.ok) { document.querySelector("main").append(el("p", "aviso", r.mensaje)); return; }
  d = r; $("#contenido").hidden = false; pintar();

  const abrir = () => { $("#eNombre").value = d.usuario.nombre; $("#ePais").value = PAISES.includes(d.usuario.pais) ? d.usuario.pais : "Otro"; $("#eNivel").value = d.usuario.nivel; $("#msg").textContent = ""; $("#eFoto").value = ""; $("#dlg").hidden = false; $("#eNombre").focus(); };
  $("#editar").addEventListener("click", abrir); $("#foto").addEventListener("click", abrir);
  $("#cancelar").addEventListener("click", () => { $("#dlg").hidden = true; });
  document.addEventListener("keydown", (e) => { if (e.key === "Escape") $("#dlg").hidden = true; });

  async function subir(cuerpo) {
    const res = await fetch("api/subir_foto.php", { method: "POST", credentials: "same-origin", body: cuerpo }); return res.json();
  }
  $("#quitar").addEventListener("click", async () => {
    const f = new FormData(); f.append("accion", "quitar"); const j = await subir(f);
    if (j.ok) { d.usuario.foto = null; pintar(); $("#msg").className = "msg ok"; $("#msg").textContent = "Foto eliminada."; } else { $("#msg").className = "msg mal"; $("#msg").textContent = j.mensaje; }
  });
  $("#guardar").addEventListener("click", async () => {
    const msg = $("#msg"); msg.className = "msg"; msg.textContent = "";
    const arch = $("#eFoto").files[0];
    if (arch) {
      if (arch.size > 3 * 1024 * 1024) { msg.className = "msg mal"; msg.textContent = "La imagen pesa más de 3 MB."; return; }
      const f = new FormData(); f.append("foto", arch); const j = await subir(f);
      if (!j.ok) { msg.className = "msg mal"; msg.textContent = j.mensaje; return; } d.usuario.foto = j.foto;
    }
    const j = await api("perfil.php", { nombre: $("#eNombre").value.trim(), pais: $("#ePais").value, nivel: +$("#eNivel").value });
    if (!j.ok) { msg.className = "msg mal"; msg.textContent = j.mensaje; return; }
    d.usuario.nombre = $("#eNombre").value.trim(); d.usuario.pais = $("#ePais").value; d.usuario.nivel = +$("#eNivel").value;
    pintar(); $("#dlg").hidden = true;
    const av = document.getElementById("navAvatar"); if (av) { av.innerHTML = ""; if (d.usuario.foto) { const i = el("img"); i.src = d.usuario.foto; i.alt = ""; av.append(i); } else av.textContent = d.usuario.nombre.charAt(0).toUpperCase(); }
  });
})();
