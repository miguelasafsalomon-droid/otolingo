#!/usr/bin/env python3
"""Construye database/otolingo.sql y los audios a partir de vocabulario.csv.

Uso:  pip install espeakng-loader      (solo para audios sintéticos)
      python3 herramientas/construir.py

- Si una palabra tiene archivo en columna 'grabacion' (carpeta herramientas/grabaciones)
  se usa esa grabación real. Si no, se genera una voz sintética en español como
  PROVISIONAL: reemplázala con la grabación de un hablante de otomí usando el mismo
  nombre de archivo (assets/audio/<slug>.mp3).
"""
import csv, os, random, subprocess, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.dirname(AQUI)
AUDIO = os.path.join(RAIZ, "assets", "audio"); os.makedirs(AUDIO, exist_ok=True)
random.seed(7)

UNIDADES = [  # id, titulo, descripcion, emoji, color
 (1, "Colores", "Los colores en otomí", "🎨", "#d6336c"),
 (2, "Animales", "Mascotas y animales de casa", "🐾", "#0b8f7a"),
 (3, "Naturaleza", "Agua, sol, luna y el cielo", "🌙", "#3a86ff"),
 (4, "Casa y comida", "Tu casa, tu cuerpo y lo que comes", "🌽", "#f08c00"),
 (5, "Saludos", "Saluda en otomí", "👋", "#7048e8"),
]
# (unidad, titulo, tipo, [slugs])  tipo 'repaso' = todas las tarjetas de la unidad
LECCIONES = [
 (1, "Colores 1", "nueva", ["roxa", "naranxa", "boxo", "theni"]),
 (1, "Colores 2", "nueva", ["kangi", "paxi", "taxi", "boti"]),
 (1, "Colores 3", "nueva", ["kaxti", "kjufoi", "gospi", "bindo"]),
 (1, "Repaso de colores", "repaso", None),
 (2, "Animales de casa", "nueva", ["mixtu", "fyo", "juiji", "badu"]),
 (2, "Repaso de animales", "repaso", None),
 (3, "Cielo y agua", "nueva", ["deje", "jadi", "zana", "tsibi"]),
 (3, "Noche e isla", "nueva", ["se", "toti", "hai"]),
 (3, "Repaso de naturaleza", "repaso", None),
 (4, "Casa y cuerpo", "nueva", ["nguu", "ye", "yofri"]),
 (4, "Maíz y té", "nueva", ["detha", "uthe"]),
 (4, "Repaso de casa y comida", "repaso", None),
 (5, "Hola, mamá", "nueva", ["jaxia", "juari", "me"]),
 (5, "Repaso de saludos", "repaso", None),
]

def q(s):  # escapar para SQL
    return "NULL" if s in (None, "") else "'" + str(s).replace("\\", "\\\\").replace("'", "''") + "'"

def leer():
    with open(os.path.join(AQUI, "vocabulario.csv"), encoding="utf-8") as f:
        return list(csv.DictReader(f))

def audios(filas):
    sint = None
    for r in filas:
        dest = os.path.join(AUDIO, r["slug"] + ".mp3"); r["audio_tipo"] = "sintetico"
        gr = r["grabacion"]
        if gr and os.path.exists(os.path.join(AQUI, "grabaciones", gr)):
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", os.path.join(AQUI, "grabaciones", gr),
                            "-c:a", "libmp3lame", "-q:a", "4", dest], check=True)
            r["audio_tipo"] = "grabacion"
        elif os.path.exists(dest) and "--rehacer" not in sys.argv:
            # conserva un audio ya existente (p. ej. una grabación que pusiste tú)
            pass  # conserva el audio que ya existe (añade su archivo en la columna 'grabacion' para marcarlo como grabación real)
        else:
            if sint is None:
                sys.path.insert(0, AQUI); import tts; sint = tts.sintetizar
            wav = dest[:-4] + ".wav"
            sint(r["pronunciacion"] or r["otomi"], wav, velocidad=110)
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-af", "volume=1.8,apad=pad_dur=0.15",
                            "-c:a", "libmp3lame", "-q:a", "4", dest], check=True)
            os.remove(wav)
        r["audio"] = "assets/audio/" + r["slug"] + ".mp3"

ESQUEMA = """-- Otolingo · base de datos (MariaDB/MySQL, utf8mb4). Generado por herramientas/construir.py
CREATE DATABASE IF NOT EXISTS otolingo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE otolingo;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS partida_juego, usuario_logro, logro, respuesta_usuario, leccion_completada, progreso,
  ejercicio_opcion, ejercicio, leccion_tarjeta, leccion, tarjeta, unidad, curso, usuario;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE curso (
  id_curso INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  idioma VARCHAR(30) NOT NULL,
  descripcion VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE unidad (
  id_unidad INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  id_curso INT UNSIGNED NOT NULL,
  orden SMALLINT UNSIGNED NOT NULL,
  titulo VARCHAR(40) NOT NULL,
  descripcion VARCHAR(100) NOT NULL,
  emoji VARCHAR(8) NOT NULL DEFAULT '📘',
  color CHAR(7) NOT NULL DEFAULT '#0b8f7a',
  FOREIGN KEY (id_curso) REFERENCES curso(id_curso) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Cada tarjeta es una palabra con su audio. Se muestra con imagen, emoji o color.
CREATE TABLE tarjeta (
  id_tarjeta INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  id_unidad INT UNSIGNED NOT NULL,
  slug VARCHAR(30) NOT NULL UNIQUE,
  espanol VARCHAR(40) NOT NULL,
  otomi VARCHAR(40) NOT NULL,
  variantes VARCHAR(120) NULL COMMENT 'Otras formas aceptadas al escribir, separadas por |',
  pronunciacion VARCHAR(60) NULL COMMENT 'Respeliado en español usado para el audio sintético',
  emoji VARCHAR(8) NULL,
  color CHAR(7) NULL,
  imagen VARCHAR(120) NULL,
  audio VARCHAR(120) NOT NULL,
  audio_tipo ENUM('grabacion','sintetico') NOT NULL DEFAULT 'sintetico',
  verificada TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = confirmada por un hablante o docente',
  observacion VARCHAR(255) NULL,
  FOREIGN KEY (id_unidad) REFERENCES unidad(id_unidad) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE leccion (
  id_leccion INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  id_unidad INT UNSIGNED NOT NULL,
  orden SMALLINT UNSIGNED NOT NULL COMMENT 'Orden global en el curso',
  titulo VARCHAR(50) NOT NULL,
  tipo ENUM('nueva','repaso') NOT NULL DEFAULT 'nueva',
  xp SMALLINT UNSIGNED NOT NULL DEFAULT 15,
  FOREIGN KEY (id_unidad) REFERENCES unidad(id_unidad) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE leccion_tarjeta (
  id_leccion INT UNSIGNED NOT NULL,
  id_tarjeta INT UNSIGNED NOT NULL,
  orden SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (id_leccion, id_tarjeta),
  FOREIGN KEY (id_leccion) REFERENCES leccion(id_leccion) ON DELETE CASCADE,
  FOREIGN KEY (id_tarjeta) REFERENCES tarjeta(id_tarjeta) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE ejercicio (
  id_ejercicio INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  id_leccion INT UNSIGNED NOT NULL,
  orden SMALLINT UNSIGNED NOT NULL,
  tipo ENUM('elegir_otomi','elegir_espanol','escuchar','parejas','escribir','dictado') NOT NULL,
  pregunta VARCHAR(150) NOT NULL,
  id_tarjeta INT UNSIGNED NULL COMMENT 'Tarjeta que es la respuesta correcta (no aplica en parejas)',
  FOREIGN KEY (id_leccion) REFERENCES leccion(id_leccion) ON DELETE CASCADE,
  FOREIGN KEY (id_tarjeta) REFERENCES tarjeta(id_tarjeta) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE ejercicio_opcion (
  id_ejercicio INT UNSIGNED NOT NULL,
  id_tarjeta INT UNSIGNED NOT NULL,
  orden SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (id_ejercicio, id_tarjeta),
  FOREIGN KEY (id_ejercicio) REFERENCES ejercicio(id_ejercicio) ON DELETE CASCADE,
  FOREIGN KEY (id_tarjeta) REFERENCES tarjeta(id_tarjeta) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE usuario (
  id_usuario INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  nombre VARCHAR(30) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  contrasena VARCHAR(255) NOT NULL,
  fecha_registro DATE NOT NULL,
  fecha_nac DATE NOT NULL,
  pais VARCHAR(50) NOT NULL,
  nivel SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  foto VARCHAR(120) NULL
) ENGINE=InnoDB;

CREATE TABLE progreso (
  id_usuario INT UNSIGNED PRIMARY KEY,
  id_curso INT UNSIGNED NOT NULL DEFAULT 1,
  porcentaje DECIMAL(5,2) NOT NULL DEFAULT 0,
  experiencia INT UNSIGNED NOT NULL DEFAULT 0,
  racha INT UNSIGNED NOT NULL DEFAULT 0,
  mejor_racha INT UNSIGNED NOT NULL DEFAULT 0,
  ultima_actividad DATE NULL,
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
  FOREIGN KEY (id_curso) REFERENCES curso(id_curso) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE leccion_completada (
  id_usuario INT UNSIGNED NOT NULL,
  id_leccion INT UNSIGNED NOT NULL,
  mejor_errores SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  veces INT UNSIGNED NOT NULL DEFAULT 1,
  xp_total INT UNSIGNED NOT NULL DEFAULT 0,
  fecha DATE NOT NULL,
  PRIMARY KEY (id_usuario, id_leccion),
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
  FOREIGN KEY (id_leccion) REFERENCES leccion(id_leccion) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE respuesta_usuario (
  id_respuesta INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  id_usuario INT UNSIGNED NOT NULL,
  id_ejercicio INT UNSIGNED NOT NULL,
  respuesta_usuario VARCHAR(80) NOT NULL,
  respuesta_correcta VARCHAR(80) NOT NULL,
  es_correcta TINYINT(1) NOT NULL,
  fecha_respuesta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
  FOREIGN KEY (id_ejercicio) REFERENCES ejercicio(id_ejercicio) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE logro (
  id_logro INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  codigo VARCHAR(30) NOT NULL UNIQUE,
  titulo VARCHAR(40) NOT NULL,
  descripcion VARCHAR(120) NOT NULL,
  emoji VARCHAR(8) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE usuario_logro (
  id_usuario INT UNSIGNED NOT NULL,
  id_logro INT UNSIGNED NOT NULL,
  fecha DATE NOT NULL,
  PRIMARY KEY (id_usuario, id_logro),
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
  FOREIGN KEY (id_logro) REFERENCES logro(id_logro) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE partida_juego (
  id_partida INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  id_usuario INT UNSIGNED NOT NULL,
  juego VARCHAR(20) NOT NULL,
  puntos INT UNSIGNED NOT NULL DEFAULT 0,
  aciertos SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  segundos INT UNSIGNED NOT NULL DEFAULT 0,
  fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

"""
LOGROS = [
 ("primera", "Primer paso", "Completa tu primera lección", "🌱"),
 ("racha3", "Constante", "Llega a 3 días de racha", "🔥"),
 ("racha7", "Una semana", "Llega a 7 días de racha", "🏅"),
 ("xp100", "100 puntos", "Junta 100 XP", "⭐"),
 ("xp500", "500 puntos", "Junta 500 XP", "🌟"),
 ("perfecta", "Sin errores", "Termina una lección sin equivocarte", "🎯"),
 ("unidad1", "Maestro de colores", "Termina la unidad de Colores", "🎨"),
 ("jugador", "A jugar", "Termina una partida en Juegos", "🎮"),
 ("curso", "Curso completo", "Termina todas las lecciones", "🏆"),
]

def generar_ejercicios(lecciones, tar):
    """Devuelve lista de ejercicios [(id_leccion, orden, tipo, pregunta, id_tarjeta, [opciones])]."""
    por_u = {}
    for t in tar.values(): por_u.setdefault(t["unidad"], []).append(t)
    out = []
    def distractores(c, k):
        mismos = [t for t in por_u[c["unidad"]] if t["id"] != c["id"]]
        otros = [t for t in tar.values() if t["unidad"] != c["unidad"]]
        random.shuffle(mismos); random.shuffle(otros)
        return (mismos + otros)[:k]
    def opciones3(c):
        o = [c] + distractores(c, 2); random.shuffle(o); return o
    for l in lecciones:
        cards = l["cards"]; ej = []
        if l["tipo"] == "nueva":
            base = cards[:]; random.shuffle(base)
            for c in base: ej.append(("elegir_otomi", f"¿Cuál de estos es «{c['espanol']}»?", c, opciones3(c)))
            if len(cards) >= 2: ej.append(("parejas", "Une cada palabra con su significado", None, cards[:4]))
            for c in random.sample(cards, len(cards)): ej.append(("escuchar", "Toca lo que escuchas", c, opciones3(c)))
            for c in random.sample(cards, min(2, len(cards))): ej.append(("elegir_espanol", f"¿Qué significa «{c['otomi']}»?", c, opciones3(c)))
            for c in random.sample(cards, min(2, len(cards))): ej.append(("escribir", f"Escribe «{c['espanol']}» en otomí", c, []))
        else:
            pool = cards[:]; random.shuffle(pool)
            n = min(len(pool), 6)
            for c in pool[:n]: ej.append(("escuchar", "Toca lo que escuchas", c, opciones3(c)))
            ej.append(("parejas", "Une cada palabra con su significado", None, pool[:4]))
            for c in pool[:n][:4]: ej.append(("elegir_espanol", f"¿Qué significa «{c['otomi']}»?", c, opciones3(c)))
            ej.append(("parejas", "Une cada palabra con su significado", None, pool[-4:]))
            for c in pool[:3]: ej.append(("dictado", "Escribe lo que escuchas", c, []))
            for c in pool[3:5]: ej.append(("escribir", f"Escribe «{c['espanol']}» en otomí", c, []))
        # intercalar para que no se repita el mismo tipo seguido
        for i in range(1, len(ej)):
            if ej[i][0] == ej[i-1][0]:
                for j in range(i+1, len(ej)):
                    if ej[j][0] != ej[i-1][0] and (i+1 >= len(ej) or ej[j][0] != ej[i+1][0] if i+1 < len(ej) else True):
                        ej[i], ej[j] = ej[j], ej[i]; break
        for n, e in enumerate(ej, 1): out.append((l["id"], n) + e)
    return out

def main():
    filas = leer(); audios(filas)
    tar = {}
    for i, r in enumerate(filas, 1):
        r["id"] = i; r["unidad"] = int(r["unidad"]); tar[r["slug"]] = r
    lecs = []
    for i, (u, tit, tipo, slugs) in enumerate(LECCIONES, 1):
        cards = [tar[s] for s in slugs] if slugs else [t for t in tar.values() if t["unidad"] == u]
        lecs.append({"id": i, "unidad": u, "titulo": tit, "tipo": tipo, "cards": cards})
    sql = [ESQUEMA]
    sql.append("INSERT INTO curso VALUES (1,'Otomí','Curso básico de otomí del Valle de Toluca, Estado de México');\n")
    for u in UNIDADES:
        sql.append(f"INSERT INTO unidad VALUES ({u[0]},1,{u[0]},{q(u[1])},{q(u[2])},{q(u[3])},{q(u[4])});")
    sql.append("")
    for r in tar.values():
        img = ("assets/img/" + r["imagen"]) if r["imagen"] else None
        sql.append("INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES "
                   f"({r['id']},{r['unidad']},{q(r['slug'])},{q(r['espanol'])},{q(r['otomi'])},{q(r['variantes'])},{q(r['pronunciacion'])},"
                   f"{q(r['emoji'])},{q(r['color'])},{q(img)},{q(r['audio'])},{q(r['audio_tipo'])},0,{q(r['observacion'])});")
    sql.append("")
    for l in lecs:
        xp = 15 if l["tipo"] == "nueva" else 10
        sql.append(f"INSERT INTO leccion VALUES ({l['id']},{l['unidad']},{l['id']},{q(l['titulo'])},{q(l['tipo'])},{xp});")
        for o, c in enumerate(l["cards"], 1):
            sql.append(f"INSERT INTO leccion_tarjeta VALUES ({l['id']},{c['id']},{o});")
    sql.append("")
    eid = 0; total = 0
    for (idl, orden, tipo, preg, c, ops) in generar_ejercicios(lecs, tar):
        eid += 1
        sql.append(f"INSERT INTO ejercicio VALUES ({eid},{idl},{orden},{q(tipo)},{q(preg)},{c['id'] if c else 'NULL'});")
        for k, o in enumerate(ops, 1):
            sql.append(f"INSERT INTO ejercicio_opcion VALUES ({eid},{o['id']},{k});")
    sql.append("")
    for i, (cod, tit, desc, em) in enumerate(LOGROS, 1):
        sql.append(f"INSERT INTO logro VALUES ({i},{q(cod)},{q(tit)},{q(desc)},{q(em)});")
    with open(os.path.join(RAIZ, "database", "otolingo.sql"), "w", encoding="utf-8") as f:
        f.write("\n".join(sql) + "\n")
    print(f"{len(tar)} tarjetas, {len(lecs)} lecciones, {eid} ejercicios, {len(UNIDADES)} unidades")

if __name__ == "__main__":
    main()
