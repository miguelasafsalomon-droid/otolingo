-- Otolingo · base de datos (MariaDB/MySQL, utf8mb4). Generado por herramientas/construir.py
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


INSERT INTO curso VALUES (1,'Otomí','Curso básico de otomí del Valle de Toluca, Estado de México');

INSERT INTO unidad VALUES (1,1,1,'Colores','Los colores en otomí','🎨','#d6336c');
INSERT INTO unidad VALUES (2,1,2,'Animales','Mascotas y animales de casa','🐾','#0b8f7a');
INSERT INTO unidad VALUES (3,1,3,'Naturaleza','Agua, sol, luna y el cielo','🌙','#3a86ff');
INSERT INTO unidad VALUES (4,1,4,'Casa y comida','Tu casa, tu cuerpo y lo que comes','🌽','#f08c00');
INSERT INTO unidad VALUES (5,1,5,'Saludos','Saluda en otomí','👋','#7048e8');

INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (1,1,'roxa','Rosa','Roxa',NULL,'rosha',NULL,'#ef8db2',NULL,'assets/audio/roxa.mp3','grabacion',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (2,1,'naranxa','Naranja','Naranxa','Naraxa','naransha',NULL,'#f29a12',NULL,'assets/audio/naranxa.mp3','grabacion',0,'En unidad1.html aparecía como Naraxa');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (3,1,'boxo','Café','Boxo',NULL,'bosho',NULL,'#7b4a2b',NULL,'assets/audio/boxo.mp3','grabacion',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (4,1,'theni','Rojo','Theni','Teni','teni',NULL,'#d82e35',NULL,'assets/audio/theni.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (5,1,'kangi','Azul','K''angi','Kangi','kangui',NULL,'#2e70d1',NULL,'assets/audio/kangi.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (6,1,'paxi','Verde','Paxi','K''apaxi|Kanga','pashi',NULL,'#329447',NULL,'assets/audio/paxi.mp3','sintetico',0,'CONFLICTO: Paxi (juego.html), K''apaxi (unidad1.html), Kanga (juegoss.html)');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (7,1,'taxi','Blanco','T''axi','Tho','tashi',NULL,'#ffffff',NULL,'assets/audio/taxi.mp3','sintetico',0,'CONFLICTO: T''axi (juego.html) vs Tho (juegoss.html)');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (8,1,'boti','Negro','Bot''i','Boti','boti',NULL,'#222222',NULL,'assets/audio/boti.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (9,1,'kaxti','Amarillo','K''axti','Kaxti','kashti',NULL,'#f5d21c',NULL,'assets/audio/kaxti.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (10,1,'kjufoi','Morado','Kjuföi','Kjufoi','kyufui',NULL,'#8052a6',NULL,'assets/audio/kjufoi.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (11,1,'gospi','Gris','Gospi',NULL,'gospi',NULL,'#a6a6a6',NULL,'assets/audio/gospi.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (12,1,'bindo','Pinto','Bindo',NULL,'bindo',NULL,'#d2b08c',NULL,'assets/audio/bindo.mp3','sintetico',0,'En juego.html se muestra como color beige/pinto');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (13,2,'mixtu','Gato','Mixtu','Mixu','mishtu','🐱',NULL,'assets/img/gato.png','assets/audio/mixtu.mp3','sintetico',0,'Mixu (duo_otomi.sql) / Mixtu (unidad_animales.html)');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (14,2,'fyo','Perro','F''yo','Yo|Fyo','fyo','🐶',NULL,'assets/img/perro.jpg','assets/audio/fyo.mp3','sintetico',0,'F''yo (memorama) / Yo (consonantes.html)');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (15,2,'juiji','Burro','Juiji','Juji','juyji','🫏',NULL,'assets/img/burro.jpg','assets/audio/juiji.mp3','sintetico',0,'Juji (duo_otomi.sql) / Juiji (unidad_animales.html)');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (16,2,'badu','Pato','Badu',NULL,'badu','🦆',NULL,NULL,'assets/audio/badu.mp3','sintetico',0,'En duo_otomi.sql Badu es ''el que pone huevos''; en unidad_animales.html es Pato');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (17,3,'deje','Agua','Deje','Dehe','dehe','💧',NULL,NULL,'assets/audio/deje.mp3','sintetico',0,'Deje (memorama) / Dehe (vocales.html)');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (18,3,'jadi','Sol','Jädi','Jadi','jadi','☀️',NULL,NULL,'assets/audio/jadi.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (19,3,'zana','Luna','Zänä','Zana','sana','🌙',NULL,NULL,'assets/audio/zana.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (20,3,'tsibi','Fuego','Tsibi',NULL,'tsibi','🔥',NULL,NULL,'assets/audio/tsibi.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (21,3,'se','Estrella','Se',NULL,'se','⭐',NULL,NULL,'assets/audio/se.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (22,3,'toti','Noche','T''ot''i','Toti','toti','🌃',NULL,NULL,'assets/audio/toti.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (23,3,'hai','Isla','Hai',NULL,'jai','🏝️',NULL,NULL,'assets/audio/hai.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (24,4,'nguu','Casa','Nguu','Ngu','nguu','🏠',NULL,NULL,'assets/audio/nguu.mp3','sintetico',0,'Nguu (memorama) / Ngu (consonantes.html)');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (25,4,'ye','Mano','Y''ë','Ye','ye','✋',NULL,NULL,'assets/audio/ye.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (26,4,'yofri','Uña','Y''ofri','Yofri','yofri','💅',NULL,NULL,'assets/audio/yofri.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (27,4,'detha','Maíz','Dethä','Detha','deta','🌽',NULL,NULL,'assets/audio/detha.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (28,4,'uthe','Té','Uthe',NULL,'ute','🍵',NULL,'assets/img/te.jpg','assets/audio/uthe.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (29,5,'jaxia','Hola','Jaxia',NULL,'jashia','👋',NULL,NULL,'assets/audio/jaxia.mp3','sintetico',0,NULL);
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (30,5,'juari','Buenos días','Juari','Humni ju me','juari','🌅',NULL,NULL,'assets/audio/juari.mp3','sintetico',0,'Juari y ''Humni ju me'' aparecen como ''buenos días'' en duo_otomi.sql');
INSERT INTO tarjeta (id_tarjeta,id_unidad,slug,espanol,otomi,variantes,pronunciacion,emoji,color,imagen,audio,audio_tipo,verificada,observacion) VALUES (31,5,'me','Mamá','Me',NULL,'me','👩',NULL,NULL,'assets/audio/me.mp3','sintetico',0,NULL);

INSERT INTO leccion VALUES (1,1,1,'Colores 1','nueva',15);
INSERT INTO leccion_tarjeta VALUES (1,1,1);
INSERT INTO leccion_tarjeta VALUES (1,2,2);
INSERT INTO leccion_tarjeta VALUES (1,3,3);
INSERT INTO leccion_tarjeta VALUES (1,4,4);
INSERT INTO leccion VALUES (2,1,2,'Colores 2','nueva',15);
INSERT INTO leccion_tarjeta VALUES (2,5,1);
INSERT INTO leccion_tarjeta VALUES (2,6,2);
INSERT INTO leccion_tarjeta VALUES (2,7,3);
INSERT INTO leccion_tarjeta VALUES (2,8,4);
INSERT INTO leccion VALUES (3,1,3,'Colores 3','nueva',15);
INSERT INTO leccion_tarjeta VALUES (3,9,1);
INSERT INTO leccion_tarjeta VALUES (3,10,2);
INSERT INTO leccion_tarjeta VALUES (3,11,3);
INSERT INTO leccion_tarjeta VALUES (3,12,4);
INSERT INTO leccion VALUES (4,1,4,'Repaso de colores','repaso',10);
INSERT INTO leccion_tarjeta VALUES (4,1,1);
INSERT INTO leccion_tarjeta VALUES (4,2,2);
INSERT INTO leccion_tarjeta VALUES (4,3,3);
INSERT INTO leccion_tarjeta VALUES (4,4,4);
INSERT INTO leccion_tarjeta VALUES (4,5,5);
INSERT INTO leccion_tarjeta VALUES (4,6,6);
INSERT INTO leccion_tarjeta VALUES (4,7,7);
INSERT INTO leccion_tarjeta VALUES (4,8,8);
INSERT INTO leccion_tarjeta VALUES (4,9,9);
INSERT INTO leccion_tarjeta VALUES (4,10,10);
INSERT INTO leccion_tarjeta VALUES (4,11,11);
INSERT INTO leccion_tarjeta VALUES (4,12,12);
INSERT INTO leccion VALUES (5,2,5,'Animales de casa','nueva',15);
INSERT INTO leccion_tarjeta VALUES (5,13,1);
INSERT INTO leccion_tarjeta VALUES (5,14,2);
INSERT INTO leccion_tarjeta VALUES (5,15,3);
INSERT INTO leccion_tarjeta VALUES (5,16,4);
INSERT INTO leccion VALUES (6,2,6,'Repaso de animales','repaso',10);
INSERT INTO leccion_tarjeta VALUES (6,13,1);
INSERT INTO leccion_tarjeta VALUES (6,14,2);
INSERT INTO leccion_tarjeta VALUES (6,15,3);
INSERT INTO leccion_tarjeta VALUES (6,16,4);
INSERT INTO leccion VALUES (7,3,7,'Cielo y agua','nueva',15);
INSERT INTO leccion_tarjeta VALUES (7,17,1);
INSERT INTO leccion_tarjeta VALUES (7,18,2);
INSERT INTO leccion_tarjeta VALUES (7,19,3);
INSERT INTO leccion_tarjeta VALUES (7,20,4);
INSERT INTO leccion VALUES (8,3,8,'Noche e isla','nueva',15);
INSERT INTO leccion_tarjeta VALUES (8,21,1);
INSERT INTO leccion_tarjeta VALUES (8,22,2);
INSERT INTO leccion_tarjeta VALUES (8,23,3);
INSERT INTO leccion VALUES (9,3,9,'Repaso de naturaleza','repaso',10);
INSERT INTO leccion_tarjeta VALUES (9,17,1);
INSERT INTO leccion_tarjeta VALUES (9,18,2);
INSERT INTO leccion_tarjeta VALUES (9,19,3);
INSERT INTO leccion_tarjeta VALUES (9,20,4);
INSERT INTO leccion_tarjeta VALUES (9,21,5);
INSERT INTO leccion_tarjeta VALUES (9,22,6);
INSERT INTO leccion_tarjeta VALUES (9,23,7);
INSERT INTO leccion VALUES (10,4,10,'Casa y cuerpo','nueva',15);
INSERT INTO leccion_tarjeta VALUES (10,24,1);
INSERT INTO leccion_tarjeta VALUES (10,25,2);
INSERT INTO leccion_tarjeta VALUES (10,26,3);
INSERT INTO leccion VALUES (11,4,11,'Maíz y té','nueva',15);
INSERT INTO leccion_tarjeta VALUES (11,27,1);
INSERT INTO leccion_tarjeta VALUES (11,28,2);
INSERT INTO leccion VALUES (12,4,12,'Repaso de casa y comida','repaso',10);
INSERT INTO leccion_tarjeta VALUES (12,24,1);
INSERT INTO leccion_tarjeta VALUES (12,25,2);
INSERT INTO leccion_tarjeta VALUES (12,26,3);
INSERT INTO leccion_tarjeta VALUES (12,27,4);
INSERT INTO leccion_tarjeta VALUES (12,28,5);
INSERT INTO leccion VALUES (13,5,13,'Hola, mamá','nueva',15);
INSERT INTO leccion_tarjeta VALUES (13,29,1);
INSERT INTO leccion_tarjeta VALUES (13,30,2);
INSERT INTO leccion_tarjeta VALUES (13,31,3);
INSERT INTO leccion VALUES (14,5,14,'Repaso de saludos','repaso',10);
INSERT INTO leccion_tarjeta VALUES (14,29,1);
INSERT INTO leccion_tarjeta VALUES (14,30,2);
INSERT INTO leccion_tarjeta VALUES (14,31,3);

INSERT INTO ejercicio VALUES (1,1,1,'elegir_otomi','¿Cuál de estos es «Rojo»?',4);
INSERT INTO ejercicio_opcion VALUES (1,5,1);
INSERT INTO ejercicio_opcion VALUES (1,4,2);
INSERT INTO ejercicio_opcion VALUES (1,8,3);
INSERT INTO ejercicio VALUES (2,1,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (2,1,1);
INSERT INTO ejercicio_opcion VALUES (2,2,2);
INSERT INTO ejercicio_opcion VALUES (2,3,3);
INSERT INTO ejercicio_opcion VALUES (2,4,4);
INSERT INTO ejercicio VALUES (3,1,3,'elegir_otomi','¿Cuál de estos es «Rosa»?',1);
INSERT INTO ejercicio_opcion VALUES (3,12,1);
INSERT INTO ejercicio_opcion VALUES (3,2,2);
INSERT INTO ejercicio_opcion VALUES (3,1,3);
INSERT INTO ejercicio VALUES (4,1,4,'escuchar','Toca lo que escuchas',4);
INSERT INTO ejercicio_opcion VALUES (4,4,1);
INSERT INTO ejercicio_opcion VALUES (4,9,2);
INSERT INTO ejercicio_opcion VALUES (4,11,3);
INSERT INTO ejercicio VALUES (5,1,5,'elegir_otomi','¿Cuál de estos es «Naranja»?',2);
INSERT INTO ejercicio_opcion VALUES (5,5,1);
INSERT INTO ejercicio_opcion VALUES (5,2,2);
INSERT INTO ejercicio_opcion VALUES (5,7,3);
INSERT INTO ejercicio VALUES (6,1,6,'elegir_espanol','¿Qué significa «Naranxa»?',2);
INSERT INTO ejercicio_opcion VALUES (6,11,1);
INSERT INTO ejercicio_opcion VALUES (6,4,2);
INSERT INTO ejercicio_opcion VALUES (6,2,3);
INSERT INTO ejercicio VALUES (7,1,7,'escuchar','Toca lo que escuchas',3);
INSERT INTO ejercicio_opcion VALUES (7,4,1);
INSERT INTO ejercicio_opcion VALUES (7,9,2);
INSERT INTO ejercicio_opcion VALUES (7,3,3);
INSERT INTO ejercicio VALUES (8,1,8,'elegir_otomi','¿Cuál de estos es «Café»?',3);
INSERT INTO ejercicio_opcion VALUES (8,12,1);
INSERT INTO ejercicio_opcion VALUES (8,11,2);
INSERT INTO ejercicio_opcion VALUES (8,3,3);
INSERT INTO ejercicio VALUES (9,1,9,'escuchar','Toca lo que escuchas',1);
INSERT INTO ejercicio_opcion VALUES (9,2,1);
INSERT INTO ejercicio_opcion VALUES (9,1,2);
INSERT INTO ejercicio_opcion VALUES (9,10,3);
INSERT INTO ejercicio VALUES (10,1,10,'escribir','Escribe «Café» en otomí',3);
INSERT INTO ejercicio VALUES (11,1,11,'elegir_espanol','¿Qué significa «Roxa»?',1);
INSERT INTO ejercicio_opcion VALUES (11,5,1);
INSERT INTO ejercicio_opcion VALUES (11,8,2);
INSERT INTO ejercicio_opcion VALUES (11,1,3);
INSERT INTO ejercicio VALUES (12,1,12,'escuchar','Toca lo que escuchas',2);
INSERT INTO ejercicio_opcion VALUES (12,2,1);
INSERT INTO ejercicio_opcion VALUES (12,10,2);
INSERT INTO ejercicio_opcion VALUES (12,4,3);
INSERT INTO ejercicio VALUES (13,1,13,'escribir','Escribe «Naranja» en otomí',2);
INSERT INTO ejercicio VALUES (14,2,1,'elegir_otomi','¿Cuál de estos es «Verde»?',6);
INSERT INTO ejercicio_opcion VALUES (14,5,1);
INSERT INTO ejercicio_opcion VALUES (14,6,2);
INSERT INTO ejercicio_opcion VALUES (14,11,3);
INSERT INTO ejercicio VALUES (15,2,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (15,5,1);
INSERT INTO ejercicio_opcion VALUES (15,6,2);
INSERT INTO ejercicio_opcion VALUES (15,7,3);
INSERT INTO ejercicio_opcion VALUES (15,8,4);
INSERT INTO ejercicio VALUES (16,2,3,'elegir_otomi','¿Cuál de estos es «Blanco»?',7);
INSERT INTO ejercicio_opcion VALUES (16,7,1);
INSERT INTO ejercicio_opcion VALUES (16,11,2);
INSERT INTO ejercicio_opcion VALUES (16,10,3);
INSERT INTO ejercicio VALUES (17,2,4,'escuchar','Toca lo que escuchas',7);
INSERT INTO ejercicio_opcion VALUES (17,7,1);
INSERT INTO ejercicio_opcion VALUES (17,8,2);
INSERT INTO ejercicio_opcion VALUES (17,5,3);
INSERT INTO ejercicio VALUES (18,2,5,'elegir_otomi','¿Cuál de estos es «Azul»?',5);
INSERT INTO ejercicio_opcion VALUES (18,5,1);
INSERT INTO ejercicio_opcion VALUES (18,12,2);
INSERT INTO ejercicio_opcion VALUES (18,1,3);
INSERT INTO ejercicio VALUES (19,2,6,'elegir_espanol','¿Qué significa «Paxi»?',6);
INSERT INTO ejercicio_opcion VALUES (19,10,1);
INSERT INTO ejercicio_opcion VALUES (19,4,2);
INSERT INTO ejercicio_opcion VALUES (19,6,3);
INSERT INTO ejercicio VALUES (20,2,7,'escuchar','Toca lo que escuchas',5);
INSERT INTO ejercicio_opcion VALUES (20,8,1);
INSERT INTO ejercicio_opcion VALUES (20,4,2);
INSERT INTO ejercicio_opcion VALUES (20,5,3);
INSERT INTO ejercicio VALUES (21,2,8,'elegir_otomi','¿Cuál de estos es «Negro»?',8);
INSERT INTO ejercicio_opcion VALUES (21,3,1);
INSERT INTO ejercicio_opcion VALUES (21,8,2);
INSERT INTO ejercicio_opcion VALUES (21,4,3);
INSERT INTO ejercicio VALUES (22,2,9,'escuchar','Toca lo que escuchas',6);
INSERT INTO ejercicio_opcion VALUES (22,6,1);
INSERT INTO ejercicio_opcion VALUES (22,1,2);
INSERT INTO ejercicio_opcion VALUES (22,4,3);
INSERT INTO ejercicio VALUES (23,2,10,'escribir','Escribe «Blanco» en otomí',7);
INSERT INTO ejercicio VALUES (24,2,11,'elegir_espanol','¿Qué significa «Bot''i»?',8);
INSERT INTO ejercicio_opcion VALUES (24,8,1);
INSERT INTO ejercicio_opcion VALUES (24,7,2);
INSERT INTO ejercicio_opcion VALUES (24,3,3);
INSERT INTO ejercicio VALUES (25,2,12,'escuchar','Toca lo que escuchas',8);
INSERT INTO ejercicio_opcion VALUES (25,6,1);
INSERT INTO ejercicio_opcion VALUES (25,12,2);
INSERT INTO ejercicio_opcion VALUES (25,8,3);
INSERT INTO ejercicio VALUES (26,2,13,'escribir','Escribe «Negro» en otomí',8);
INSERT INTO ejercicio VALUES (27,3,1,'elegir_otomi','¿Cuál de estos es «Gris»?',11);
INSERT INTO ejercicio_opcion VALUES (27,12,1);
INSERT INTO ejercicio_opcion VALUES (27,7,2);
INSERT INTO ejercicio_opcion VALUES (27,11,3);
INSERT INTO ejercicio VALUES (28,3,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (28,9,1);
INSERT INTO ejercicio_opcion VALUES (28,10,2);
INSERT INTO ejercicio_opcion VALUES (28,11,3);
INSERT INTO ejercicio_opcion VALUES (28,12,4);
INSERT INTO ejercicio VALUES (29,3,3,'elegir_otomi','¿Cuál de estos es «Amarillo»?',9);
INSERT INTO ejercicio_opcion VALUES (29,5,1);
INSERT INTO ejercicio_opcion VALUES (29,8,2);
INSERT INTO ejercicio_opcion VALUES (29,9,3);
INSERT INTO ejercicio VALUES (30,3,4,'escuchar','Toca lo que escuchas',11);
INSERT INTO ejercicio_opcion VALUES (30,3,1);
INSERT INTO ejercicio_opcion VALUES (30,11,2);
INSERT INTO ejercicio_opcion VALUES (30,2,3);
INSERT INTO ejercicio VALUES (31,3,5,'elegir_otomi','¿Cuál de estos es «Pinto»?',12);
INSERT INTO ejercicio_opcion VALUES (31,9,1);
INSERT INTO ejercicio_opcion VALUES (31,12,2);
INSERT INTO ejercicio_opcion VALUES (31,4,3);
INSERT INTO ejercicio VALUES (32,3,6,'elegir_espanol','¿Qué significa «K''axti»?',9);
INSERT INTO ejercicio_opcion VALUES (32,11,1);
INSERT INTO ejercicio_opcion VALUES (32,3,2);
INSERT INTO ejercicio_opcion VALUES (32,9,3);
INSERT INTO ejercicio VALUES (33,3,7,'escuchar','Toca lo que escuchas',10);
INSERT INTO ejercicio_opcion VALUES (33,10,1);
INSERT INTO ejercicio_opcion VALUES (33,8,2);
INSERT INTO ejercicio_opcion VALUES (33,2,3);
INSERT INTO ejercicio VALUES (34,3,8,'elegir_otomi','¿Cuál de estos es «Morado»?',10);
INSERT INTO ejercicio_opcion VALUES (34,10,1);
INSERT INTO ejercicio_opcion VALUES (34,2,2);
INSERT INTO ejercicio_opcion VALUES (34,5,3);
INSERT INTO ejercicio VALUES (35,3,9,'escuchar','Toca lo que escuchas',9);
INSERT INTO ejercicio_opcion VALUES (35,7,1);
INSERT INTO ejercicio_opcion VALUES (35,9,2);
INSERT INTO ejercicio_opcion VALUES (35,10,3);
INSERT INTO ejercicio VALUES (36,3,10,'escribir','Escribe «Amarillo» en otomí',9);
INSERT INTO ejercicio VALUES (37,3,11,'elegir_espanol','¿Qué significa «Kjuföi»?',10);
INSERT INTO ejercicio_opcion VALUES (37,10,1);
INSERT INTO ejercicio_opcion VALUES (37,2,2);
INSERT INTO ejercicio_opcion VALUES (37,5,3);
INSERT INTO ejercicio VALUES (38,3,12,'escuchar','Toca lo que escuchas',12);
INSERT INTO ejercicio_opcion VALUES (38,2,1);
INSERT INTO ejercicio_opcion VALUES (38,10,2);
INSERT INTO ejercicio_opcion VALUES (38,12,3);
INSERT INTO ejercicio VALUES (39,3,13,'escribir','Escribe «Pinto» en otomí',12);
INSERT INTO ejercicio VALUES (40,4,1,'escuchar','Toca lo que escuchas',7);
INSERT INTO ejercicio_opcion VALUES (40,5,1);
INSERT INTO ejercicio_opcion VALUES (40,9,2);
INSERT INTO ejercicio_opcion VALUES (40,7,3);
INSERT INTO ejercicio VALUES (41,4,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (41,7,1);
INSERT INTO ejercicio_opcion VALUES (41,5,2);
INSERT INTO ejercicio_opcion VALUES (41,2,3);
INSERT INTO ejercicio_opcion VALUES (41,11,4);
INSERT INTO ejercicio VALUES (42,4,3,'escuchar','Toca lo que escuchas',2);
INSERT INTO ejercicio_opcion VALUES (42,2,1);
INSERT INTO ejercicio_opcion VALUES (42,11,2);
INSERT INTO ejercicio_opcion VALUES (42,7,3);
INSERT INTO ejercicio VALUES (43,4,4,'elegir_espanol','¿Qué significa «T''axi»?',7);
INSERT INTO ejercicio_opcion VALUES (43,7,1);
INSERT INTO ejercicio_opcion VALUES (43,10,2);
INSERT INTO ejercicio_opcion VALUES (43,9,3);
INSERT INTO ejercicio VALUES (44,4,5,'escuchar','Toca lo que escuchas',10);
INSERT INTO ejercicio_opcion VALUES (44,1,1);
INSERT INTO ejercicio_opcion VALUES (44,3,2);
INSERT INTO ejercicio_opcion VALUES (44,10,3);
INSERT INTO ejercicio VALUES (45,4,6,'elegir_espanol','¿Qué significa «K''angi»?',5);
INSERT INTO ejercicio_opcion VALUES (45,5,1);
INSERT INTO ejercicio_opcion VALUES (45,2,2);
INSERT INTO ejercicio_opcion VALUES (45,10,3);
INSERT INTO ejercicio VALUES (46,4,7,'escuchar','Toca lo que escuchas',5);
INSERT INTO ejercicio_opcion VALUES (46,5,1);
INSERT INTO ejercicio_opcion VALUES (46,7,2);
INSERT INTO ejercicio_opcion VALUES (46,4,3);
INSERT INTO ejercicio VALUES (47,4,8,'elegir_espanol','¿Qué significa «Naranxa»?',2);
INSERT INTO ejercicio_opcion VALUES (47,5,1);
INSERT INTO ejercicio_opcion VALUES (47,2,2);
INSERT INTO ejercicio_opcion VALUES (47,1,3);
INSERT INTO ejercicio VALUES (48,4,9,'escuchar','Toca lo que escuchas',9);
INSERT INTO ejercicio_opcion VALUES (48,3,1);
INSERT INTO ejercicio_opcion VALUES (48,9,2);
INSERT INTO ejercicio_opcion VALUES (48,8,3);
INSERT INTO ejercicio VALUES (49,4,10,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (49,12,1);
INSERT INTO ejercicio_opcion VALUES (49,4,2);
INSERT INTO ejercicio_opcion VALUES (49,6,3);
INSERT INTO ejercicio_opcion VALUES (49,3,4);
INSERT INTO ejercicio VALUES (50,4,11,'elegir_espanol','¿Qué significa «Gospi»?',11);
INSERT INTO ejercicio_opcion VALUES (50,9,1);
INSERT INTO ejercicio_opcion VALUES (50,11,2);
INSERT INTO ejercicio_opcion VALUES (50,3,3);
INSERT INTO ejercicio VALUES (51,4,12,'escuchar','Toca lo que escuchas',11);
INSERT INTO ejercicio_opcion VALUES (51,11,1);
INSERT INTO ejercicio_opcion VALUES (51,4,2);
INSERT INTO ejercicio_opcion VALUES (51,10,3);
INSERT INTO ejercicio VALUES (52,4,13,'dictado','Escribe lo que escuchas',7);
INSERT INTO ejercicio VALUES (53,4,14,'escribir','Escribe «Gris» en otomí',11);
INSERT INTO ejercicio VALUES (54,4,15,'dictado','Escribe lo que escuchas',2);
INSERT INTO ejercicio VALUES (55,4,16,'dictado','Escribe lo que escuchas',5);
INSERT INTO ejercicio VALUES (56,4,17,'escribir','Escribe «Morado» en otomí',10);
INSERT INTO ejercicio VALUES (57,5,1,'elegir_otomi','¿Cuál de estos es «Gato»?',13);
INSERT INTO ejercicio_opcion VALUES (57,16,1);
INSERT INTO ejercicio_opcion VALUES (57,14,2);
INSERT INTO ejercicio_opcion VALUES (57,13,3);
INSERT INTO ejercicio VALUES (58,5,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (58,13,1);
INSERT INTO ejercicio_opcion VALUES (58,14,2);
INSERT INTO ejercicio_opcion VALUES (58,15,3);
INSERT INTO ejercicio_opcion VALUES (58,16,4);
INSERT INTO ejercicio VALUES (59,5,3,'elegir_otomi','¿Cuál de estos es «Perro»?',14);
INSERT INTO ejercicio_opcion VALUES (59,14,1);
INSERT INTO ejercicio_opcion VALUES (59,16,2);
INSERT INTO ejercicio_opcion VALUES (59,13,3);
INSERT INTO ejercicio VALUES (60,5,4,'escuchar','Toca lo que escuchas',13);
INSERT INTO ejercicio_opcion VALUES (60,15,1);
INSERT INTO ejercicio_opcion VALUES (60,14,2);
INSERT INTO ejercicio_opcion VALUES (60,13,3);
INSERT INTO ejercicio VALUES (61,5,5,'elegir_otomi','¿Cuál de estos es «Burro»?',15);
INSERT INTO ejercicio_opcion VALUES (61,13,1);
INSERT INTO ejercicio_opcion VALUES (61,15,2);
INSERT INTO ejercicio_opcion VALUES (61,14,3);
INSERT INTO ejercicio VALUES (62,5,6,'elegir_espanol','¿Qué significa «Juiji»?',15);
INSERT INTO ejercicio_opcion VALUES (62,14,1);
INSERT INTO ejercicio_opcion VALUES (62,15,2);
INSERT INTO ejercicio_opcion VALUES (62,16,3);
INSERT INTO ejercicio VALUES (63,5,7,'escuchar','Toca lo que escuchas',16);
INSERT INTO ejercicio_opcion VALUES (63,13,1);
INSERT INTO ejercicio_opcion VALUES (63,16,2);
INSERT INTO ejercicio_opcion VALUES (63,14,3);
INSERT INTO ejercicio VALUES (64,5,8,'elegir_otomi','¿Cuál de estos es «Pato»?',16);
INSERT INTO ejercicio_opcion VALUES (64,16,1);
INSERT INTO ejercicio_opcion VALUES (64,14,2);
INSERT INTO ejercicio_opcion VALUES (64,13,3);
INSERT INTO ejercicio VALUES (65,5,9,'escuchar','Toca lo que escuchas',15);
INSERT INTO ejercicio_opcion VALUES (65,14,1);
INSERT INTO ejercicio_opcion VALUES (65,16,2);
INSERT INTO ejercicio_opcion VALUES (65,15,3);
INSERT INTO ejercicio VALUES (66,5,10,'escribir','Escribe «Pato» en otomí',16);
INSERT INTO ejercicio VALUES (67,5,11,'elegir_espanol','¿Qué significa «Badu»?',16);
INSERT INTO ejercicio_opcion VALUES (67,16,1);
INSERT INTO ejercicio_opcion VALUES (67,14,2);
INSERT INTO ejercicio_opcion VALUES (67,13,3);
INSERT INTO ejercicio VALUES (68,5,12,'escuchar','Toca lo que escuchas',14);
INSERT INTO ejercicio_opcion VALUES (68,16,1);
INSERT INTO ejercicio_opcion VALUES (68,15,2);
INSERT INTO ejercicio_opcion VALUES (68,14,3);
INSERT INTO ejercicio VALUES (69,5,13,'escribir','Escribe «Gato» en otomí',13);
INSERT INTO ejercicio VALUES (70,6,1,'escuchar','Toca lo que escuchas',16);
INSERT INTO ejercicio_opcion VALUES (70,13,1);
INSERT INTO ejercicio_opcion VALUES (70,16,2);
INSERT INTO ejercicio_opcion VALUES (70,15,3);
INSERT INTO ejercicio VALUES (71,6,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (71,16,1);
INSERT INTO ejercicio_opcion VALUES (71,15,2);
INSERT INTO ejercicio_opcion VALUES (71,13,3);
INSERT INTO ejercicio_opcion VALUES (71,14,4);
INSERT INTO ejercicio VALUES (72,6,3,'escuchar','Toca lo que escuchas',13);
INSERT INTO ejercicio_opcion VALUES (72,16,1);
INSERT INTO ejercicio_opcion VALUES (72,13,2);
INSERT INTO ejercicio_opcion VALUES (72,15,3);
INSERT INTO ejercicio VALUES (73,6,4,'elegir_espanol','¿Qué significa «Badu»?',16);
INSERT INTO ejercicio_opcion VALUES (73,13,1);
INSERT INTO ejercicio_opcion VALUES (73,14,2);
INSERT INTO ejercicio_opcion VALUES (73,16,3);
INSERT INTO ejercicio VALUES (74,6,5,'escuchar','Toca lo que escuchas',15);
INSERT INTO ejercicio_opcion VALUES (74,13,1);
INSERT INTO ejercicio_opcion VALUES (74,15,2);
INSERT INTO ejercicio_opcion VALUES (74,14,3);
INSERT INTO ejercicio VALUES (75,6,6,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (75,16,1);
INSERT INTO ejercicio_opcion VALUES (75,15,2);
INSERT INTO ejercicio_opcion VALUES (75,13,3);
INSERT INTO ejercicio_opcion VALUES (75,14,4);
INSERT INTO ejercicio VALUES (76,6,7,'elegir_espanol','¿Qué significa «Juiji»?',15);
INSERT INTO ejercicio_opcion VALUES (76,13,1);
INSERT INTO ejercicio_opcion VALUES (76,15,2);
INSERT INTO ejercicio_opcion VALUES (76,16,3);
INSERT INTO ejercicio VALUES (77,6,8,'escuchar','Toca lo que escuchas',14);
INSERT INTO ejercicio_opcion VALUES (77,13,1);
INSERT INTO ejercicio_opcion VALUES (77,15,2);
INSERT INTO ejercicio_opcion VALUES (77,14,3);
INSERT INTO ejercicio VALUES (78,6,9,'elegir_espanol','¿Qué significa «F''yo»?',14);
INSERT INTO ejercicio_opcion VALUES (78,14,1);
INSERT INTO ejercicio_opcion VALUES (78,15,2);
INSERT INTO ejercicio_opcion VALUES (78,13,3);
INSERT INTO ejercicio VALUES (79,6,10,'escribir','Escribe «Perro» en otomí',14);
INSERT INTO ejercicio VALUES (80,6,11,'dictado','Escribe lo que escuchas',16);
INSERT INTO ejercicio VALUES (81,6,12,'elegir_espanol','¿Qué significa «Mixtu»?',13);
INSERT INTO ejercicio_opcion VALUES (81,14,1);
INSERT INTO ejercicio_opcion VALUES (81,16,2);
INSERT INTO ejercicio_opcion VALUES (81,13,3);
INSERT INTO ejercicio VALUES (82,6,13,'dictado','Escribe lo que escuchas',13);
INSERT INTO ejercicio VALUES (83,6,14,'dictado','Escribe lo que escuchas',15);
INSERT INTO ejercicio VALUES (84,7,1,'elegir_otomi','¿Cuál de estos es «Sol»?',18);
INSERT INTO ejercicio_opcion VALUES (84,17,1);
INSERT INTO ejercicio_opcion VALUES (84,18,2);
INSERT INTO ejercicio_opcion VALUES (84,19,3);
INSERT INTO ejercicio VALUES (85,7,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (85,17,1);
INSERT INTO ejercicio_opcion VALUES (85,18,2);
INSERT INTO ejercicio_opcion VALUES (85,19,3);
INSERT INTO ejercicio_opcion VALUES (85,20,4);
INSERT INTO ejercicio VALUES (86,7,3,'elegir_otomi','¿Cuál de estos es «Fuego»?',20);
INSERT INTO ejercicio_opcion VALUES (86,21,1);
INSERT INTO ejercicio_opcion VALUES (86,18,2);
INSERT INTO ejercicio_opcion VALUES (86,20,3);
INSERT INTO ejercicio VALUES (87,7,4,'escuchar','Toca lo que escuchas',19);
INSERT INTO ejercicio_opcion VALUES (87,19,1);
INSERT INTO ejercicio_opcion VALUES (87,23,2);
INSERT INTO ejercicio_opcion VALUES (87,22,3);
INSERT INTO ejercicio VALUES (88,7,5,'elegir_otomi','¿Cuál de estos es «Luna»?',19);
INSERT INTO ejercicio_opcion VALUES (88,22,1);
INSERT INTO ejercicio_opcion VALUES (88,17,2);
INSERT INTO ejercicio_opcion VALUES (88,19,3);
INSERT INTO ejercicio VALUES (89,7,6,'elegir_espanol','¿Qué significa «Deje»?',17);
INSERT INTO ejercicio_opcion VALUES (89,17,1);
INSERT INTO ejercicio_opcion VALUES (89,18,2);
INSERT INTO ejercicio_opcion VALUES (89,23,3);
INSERT INTO ejercicio VALUES (90,7,7,'escuchar','Toca lo que escuchas',18);
INSERT INTO ejercicio_opcion VALUES (90,19,1);
INSERT INTO ejercicio_opcion VALUES (90,18,2);
INSERT INTO ejercicio_opcion VALUES (90,17,3);
INSERT INTO ejercicio VALUES (91,7,8,'elegir_otomi','¿Cuál de estos es «Agua»?',17);
INSERT INTO ejercicio_opcion VALUES (91,17,1);
INSERT INTO ejercicio_opcion VALUES (91,22,2);
INSERT INTO ejercicio_opcion VALUES (91,21,3);
INSERT INTO ejercicio VALUES (92,7,9,'escuchar','Toca lo que escuchas',17);
INSERT INTO ejercicio_opcion VALUES (92,21,1);
INSERT INTO ejercicio_opcion VALUES (92,17,2);
INSERT INTO ejercicio_opcion VALUES (92,18,3);
INSERT INTO ejercicio VALUES (93,7,10,'escribir','Escribe «Fuego» en otomí',20);
INSERT INTO ejercicio VALUES (94,7,11,'elegir_espanol','¿Qué significa «Zänä»?',19);
INSERT INTO ejercicio_opcion VALUES (94,19,1);
INSERT INTO ejercicio_opcion VALUES (94,20,2);
INSERT INTO ejercicio_opcion VALUES (94,18,3);
INSERT INTO ejercicio VALUES (95,7,12,'escuchar','Toca lo que escuchas',20);
INSERT INTO ejercicio_opcion VALUES (95,22,1);
INSERT INTO ejercicio_opcion VALUES (95,20,2);
INSERT INTO ejercicio_opcion VALUES (95,18,3);
INSERT INTO ejercicio VALUES (96,7,13,'escribir','Escribe «Sol» en otomí',18);
INSERT INTO ejercicio VALUES (97,8,1,'elegir_otomi','¿Cuál de estos es «Estrella»?',21);
INSERT INTO ejercicio_opcion VALUES (97,18,1);
INSERT INTO ejercicio_opcion VALUES (97,21,2);
INSERT INTO ejercicio_opcion VALUES (97,20,3);
INSERT INTO ejercicio VALUES (98,8,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (98,21,1);
INSERT INTO ejercicio_opcion VALUES (98,22,2);
INSERT INTO ejercicio_opcion VALUES (98,23,3);
INSERT INTO ejercicio VALUES (99,8,3,'elegir_otomi','¿Cuál de estos es «Isla»?',23);
INSERT INTO ejercicio_opcion VALUES (99,21,1);
INSERT INTO ejercicio_opcion VALUES (99,23,2);
INSERT INTO ejercicio_opcion VALUES (99,22,3);
INSERT INTO ejercicio VALUES (100,8,4,'elegir_espanol','¿Qué significa «T''ot''i»?',22);
INSERT INTO ejercicio_opcion VALUES (100,17,1);
INSERT INTO ejercicio_opcion VALUES (100,23,2);
INSERT INTO ejercicio_opcion VALUES (100,22,3);
INSERT INTO ejercicio VALUES (101,8,5,'escuchar','Toca lo que escuchas',22);
INSERT INTO ejercicio_opcion VALUES (101,20,1);
INSERT INTO ejercicio_opcion VALUES (101,21,2);
INSERT INTO ejercicio_opcion VALUES (101,22,3);
INSERT INTO ejercicio VALUES (102,8,6,'elegir_otomi','¿Cuál de estos es «Noche»?',22);
INSERT INTO ejercicio_opcion VALUES (102,22,1);
INSERT INTO ejercicio_opcion VALUES (102,17,2);
INSERT INTO ejercicio_opcion VALUES (102,23,3);
INSERT INTO ejercicio VALUES (103,8,7,'escuchar','Toca lo que escuchas',21);
INSERT INTO ejercicio_opcion VALUES (103,21,1);
INSERT INTO ejercicio_opcion VALUES (103,20,2);
INSERT INTO ejercicio_opcion VALUES (103,18,3);
INSERT INTO ejercicio VALUES (104,8,8,'escribir','Escribe «Isla» en otomí',23);
INSERT INTO ejercicio VALUES (105,8,9,'elegir_espanol','¿Qué significa «Se»?',21);
INSERT INTO ejercicio_opcion VALUES (105,22,1);
INSERT INTO ejercicio_opcion VALUES (105,21,2);
INSERT INTO ejercicio_opcion VALUES (105,20,3);
INSERT INTO ejercicio VALUES (106,8,10,'escuchar','Toca lo que escuchas',23);
INSERT INTO ejercicio_opcion VALUES (106,21,1);
INSERT INTO ejercicio_opcion VALUES (106,18,2);
INSERT INTO ejercicio_opcion VALUES (106,23,3);
INSERT INTO ejercicio VALUES (107,8,11,'escribir','Escribe «Estrella» en otomí',21);
INSERT INTO ejercicio VALUES (108,9,1,'escuchar','Toca lo que escuchas',23);
INSERT INTO ejercicio_opcion VALUES (108,21,1);
INSERT INTO ejercicio_opcion VALUES (108,18,2);
INSERT INTO ejercicio_opcion VALUES (108,23,3);
INSERT INTO ejercicio VALUES (109,9,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (109,23,1);
INSERT INTO ejercicio_opcion VALUES (109,22,2);
INSERT INTO ejercicio_opcion VALUES (109,18,3);
INSERT INTO ejercicio_opcion VALUES (109,17,4);
INSERT INTO ejercicio VALUES (110,9,3,'escuchar','Toca lo que escuchas',18);
INSERT INTO ejercicio_opcion VALUES (110,18,1);
INSERT INTO ejercicio_opcion VALUES (110,22,2);
INSERT INTO ejercicio_opcion VALUES (110,19,3);
INSERT INTO ejercicio VALUES (111,9,4,'elegir_espanol','¿Qué significa «Hai»?',23);
INSERT INTO ejercicio_opcion VALUES (111,19,1);
INSERT INTO ejercicio_opcion VALUES (111,21,2);
INSERT INTO ejercicio_opcion VALUES (111,23,3);
INSERT INTO ejercicio VALUES (112,9,5,'escuchar','Toca lo que escuchas',19);
INSERT INTO ejercicio_opcion VALUES (112,20,1);
INSERT INTO ejercicio_opcion VALUES (112,22,2);
INSERT INTO ejercicio_opcion VALUES (112,19,3);
INSERT INTO ejercicio VALUES (113,9,6,'elegir_espanol','¿Qué significa «T''ot''i»?',22);
INSERT INTO ejercicio_opcion VALUES (113,22,1);
INSERT INTO ejercicio_opcion VALUES (113,23,2);
INSERT INTO ejercicio_opcion VALUES (113,21,3);
INSERT INTO ejercicio VALUES (114,9,7,'escuchar','Toca lo que escuchas',22);
INSERT INTO ejercicio_opcion VALUES (114,22,1);
INSERT INTO ejercicio_opcion VALUES (114,20,2);
INSERT INTO ejercicio_opcion VALUES (114,21,3);
INSERT INTO ejercicio VALUES (115,9,8,'elegir_espanol','¿Qué significa «Jädi»?',18);
INSERT INTO ejercicio_opcion VALUES (115,21,1);
INSERT INTO ejercicio_opcion VALUES (115,18,2);
INSERT INTO ejercicio_opcion VALUES (115,17,3);
INSERT INTO ejercicio VALUES (116,9,9,'escuchar','Toca lo que escuchas',20);
INSERT INTO ejercicio_opcion VALUES (116,17,1);
INSERT INTO ejercicio_opcion VALUES (116,18,2);
INSERT INTO ejercicio_opcion VALUES (116,20,3);
INSERT INTO ejercicio VALUES (117,9,10,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (117,17,1);
INSERT INTO ejercicio_opcion VALUES (117,19,2);
INSERT INTO ejercicio_opcion VALUES (117,20,3);
INSERT INTO ejercicio_opcion VALUES (117,21,4);
INSERT INTO ejercicio VALUES (118,9,11,'elegir_espanol','¿Qué significa «Deje»?',17);
INSERT INTO ejercicio_opcion VALUES (118,17,1);
INSERT INTO ejercicio_opcion VALUES (118,19,2);
INSERT INTO ejercicio_opcion VALUES (118,23,3);
INSERT INTO ejercicio VALUES (119,9,12,'escuchar','Toca lo que escuchas',17);
INSERT INTO ejercicio_opcion VALUES (119,21,1);
INSERT INTO ejercicio_opcion VALUES (119,17,2);
INSERT INTO ejercicio_opcion VALUES (119,19,3);
INSERT INTO ejercicio VALUES (120,9,13,'dictado','Escribe lo que escuchas',23);
INSERT INTO ejercicio VALUES (121,9,14,'escribir','Escribe «Agua» en otomí',17);
INSERT INTO ejercicio VALUES (122,9,15,'dictado','Escribe lo que escuchas',18);
INSERT INTO ejercicio VALUES (123,9,16,'dictado','Escribe lo que escuchas',22);
INSERT INTO ejercicio VALUES (124,9,17,'escribir','Escribe «Luna» en otomí',19);
INSERT INTO ejercicio VALUES (125,10,1,'elegir_otomi','¿Cuál de estos es «Uña»?',26);
INSERT INTO ejercicio_opcion VALUES (125,26,1);
INSERT INTO ejercicio_opcion VALUES (125,25,2);
INSERT INTO ejercicio_opcion VALUES (125,27,3);
INSERT INTO ejercicio VALUES (126,10,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (126,24,1);
INSERT INTO ejercicio_opcion VALUES (126,25,2);
INSERT INTO ejercicio_opcion VALUES (126,26,3);
INSERT INTO ejercicio VALUES (127,10,3,'elegir_otomi','¿Cuál de estos es «Mano»?',25);
INSERT INTO ejercicio_opcion VALUES (127,24,1);
INSERT INTO ejercicio_opcion VALUES (127,25,2);
INSERT INTO ejercicio_opcion VALUES (127,26,3);
INSERT INTO ejercicio VALUES (128,10,4,'elegir_espanol','¿Qué significa «Y''ofri»?',26);
INSERT INTO ejercicio_opcion VALUES (128,25,1);
INSERT INTO ejercicio_opcion VALUES (128,27,2);
INSERT INTO ejercicio_opcion VALUES (128,26,3);
INSERT INTO ejercicio VALUES (129,10,5,'escuchar','Toca lo que escuchas',24);
INSERT INTO ejercicio_opcion VALUES (129,24,1);
INSERT INTO ejercicio_opcion VALUES (129,28,2);
INSERT INTO ejercicio_opcion VALUES (129,26,3);
INSERT INTO ejercicio VALUES (130,10,6,'elegir_otomi','¿Cuál de estos es «Casa»?',24);
INSERT INTO ejercicio_opcion VALUES (130,24,1);
INSERT INTO ejercicio_opcion VALUES (130,26,2);
INSERT INTO ejercicio_opcion VALUES (130,28,3);
INSERT INTO ejercicio VALUES (131,10,7,'escuchar','Toca lo que escuchas',26);
INSERT INTO ejercicio_opcion VALUES (131,27,1);
INSERT INTO ejercicio_opcion VALUES (131,25,2);
INSERT INTO ejercicio_opcion VALUES (131,26,3);
INSERT INTO ejercicio VALUES (132,10,8,'escribir','Escribe «Uña» en otomí',26);
INSERT INTO ejercicio VALUES (133,10,9,'elegir_espanol','¿Qué significa «Nguu»?',24);
INSERT INTO ejercicio_opcion VALUES (133,25,1);
INSERT INTO ejercicio_opcion VALUES (133,28,2);
INSERT INTO ejercicio_opcion VALUES (133,24,3);
INSERT INTO ejercicio VALUES (134,10,10,'escuchar','Toca lo que escuchas',25);
INSERT INTO ejercicio_opcion VALUES (134,27,1);
INSERT INTO ejercicio_opcion VALUES (134,25,2);
INSERT INTO ejercicio_opcion VALUES (134,26,3);
INSERT INTO ejercicio VALUES (135,10,11,'escribir','Escribe «Casa» en otomí',24);
INSERT INTO ejercicio VALUES (136,11,1,'elegir_otomi','¿Cuál de estos es «Maíz»?',27);
INSERT INTO ejercicio_opcion VALUES (136,27,1);
INSERT INTO ejercicio_opcion VALUES (136,28,2);
INSERT INTO ejercicio_opcion VALUES (136,26,3);
INSERT INTO ejercicio VALUES (137,11,2,'escuchar','Toca lo que escuchas',27);
INSERT INTO ejercicio_opcion VALUES (137,28,1);
INSERT INTO ejercicio_opcion VALUES (137,25,2);
INSERT INTO ejercicio_opcion VALUES (137,27,3);
INSERT INTO ejercicio VALUES (138,11,3,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (138,27,1);
INSERT INTO ejercicio_opcion VALUES (138,28,2);
INSERT INTO ejercicio VALUES (139,11,4,'elegir_otomi','¿Cuál de estos es «Té»?',28);
INSERT INTO ejercicio_opcion VALUES (139,24,1);
INSERT INTO ejercicio_opcion VALUES (139,25,2);
INSERT INTO ejercicio_opcion VALUES (139,28,3);
INSERT INTO ejercicio VALUES (140,11,5,'escuchar','Toca lo que escuchas',28);
INSERT INTO ejercicio_opcion VALUES (140,28,1);
INSERT INTO ejercicio_opcion VALUES (140,25,2);
INSERT INTO ejercicio_opcion VALUES (140,24,3);
INSERT INTO ejercicio VALUES (141,11,6,'elegir_espanol','¿Qué significa «Uthe»?',28);
INSERT INTO ejercicio_opcion VALUES (141,28,1);
INSERT INTO ejercicio_opcion VALUES (141,26,2);
INSERT INTO ejercicio_opcion VALUES (141,25,3);
INSERT INTO ejercicio VALUES (142,11,7,'elegir_espanol','¿Qué significa «Dethä»?',27);
INSERT INTO ejercicio_opcion VALUES (142,25,1);
INSERT INTO ejercicio_opcion VALUES (142,28,2);
INSERT INTO ejercicio_opcion VALUES (142,27,3);
INSERT INTO ejercicio VALUES (143,11,8,'escribir','Escribe «Té» en otomí',28);
INSERT INTO ejercicio VALUES (144,11,9,'escribir','Escribe «Maíz» en otomí',27);
INSERT INTO ejercicio VALUES (145,12,1,'escuchar','Toca lo que escuchas',26);
INSERT INTO ejercicio_opcion VALUES (145,28,1);
INSERT INTO ejercicio_opcion VALUES (145,26,2);
INSERT INTO ejercicio_opcion VALUES (145,24,3);
INSERT INTO ejercicio VALUES (146,12,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (146,26,1);
INSERT INTO ejercicio_opcion VALUES (146,27,2);
INSERT INTO ejercicio_opcion VALUES (146,24,3);
INSERT INTO ejercicio_opcion VALUES (146,28,4);
INSERT INTO ejercicio VALUES (147,12,3,'escuchar','Toca lo que escuchas',24);
INSERT INTO ejercicio_opcion VALUES (147,24,1);
INSERT INTO ejercicio_opcion VALUES (147,27,2);
INSERT INTO ejercicio_opcion VALUES (147,25,3);
INSERT INTO ejercicio VALUES (148,12,4,'elegir_espanol','¿Qué significa «Y''ofri»?',26);
INSERT INTO ejercicio_opcion VALUES (148,26,1);
INSERT INTO ejercicio_opcion VALUES (148,24,2);
INSERT INTO ejercicio_opcion VALUES (148,28,3);
INSERT INTO ejercicio VALUES (149,12,5,'escuchar','Toca lo que escuchas',25);
INSERT INTO ejercicio_opcion VALUES (149,28,1);
INSERT INTO ejercicio_opcion VALUES (149,25,2);
INSERT INTO ejercicio_opcion VALUES (149,27,3);
INSERT INTO ejercicio VALUES (150,12,6,'elegir_espanol','¿Qué significa «Dethä»?',27);
INSERT INTO ejercicio_opcion VALUES (150,24,1);
INSERT INTO ejercicio_opcion VALUES (150,27,2);
INSERT INTO ejercicio_opcion VALUES (150,26,3);
INSERT INTO ejercicio VALUES (151,12,7,'escuchar','Toca lo que escuchas',28);
INSERT INTO ejercicio_opcion VALUES (151,26,1);
INSERT INTO ejercicio_opcion VALUES (151,25,2);
INSERT INTO ejercicio_opcion VALUES (151,28,3);
INSERT INTO ejercicio VALUES (152,12,8,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (152,27,1);
INSERT INTO ejercicio_opcion VALUES (152,24,2);
INSERT INTO ejercicio_opcion VALUES (152,28,3);
INSERT INTO ejercicio_opcion VALUES (152,25,4);
INSERT INTO ejercicio VALUES (153,12,9,'elegir_espanol','¿Qué significa «Nguu»?',24);
INSERT INTO ejercicio_opcion VALUES (153,25,1);
INSERT INTO ejercicio_opcion VALUES (153,24,2);
INSERT INTO ejercicio_opcion VALUES (153,28,3);
INSERT INTO ejercicio VALUES (154,12,10,'dictado','Escribe lo que escuchas',26);
INSERT INTO ejercicio VALUES (155,12,11,'escuchar','Toca lo que escuchas',27);
INSERT INTO ejercicio_opcion VALUES (155,25,1);
INSERT INTO ejercicio_opcion VALUES (155,26,2);
INSERT INTO ejercicio_opcion VALUES (155,27,3);
INSERT INTO ejercicio VALUES (156,12,12,'elegir_espanol','¿Qué significa «Uthe»?',28);
INSERT INTO ejercicio_opcion VALUES (156,28,1);
INSERT INTO ejercicio_opcion VALUES (156,24,2);
INSERT INTO ejercicio_opcion VALUES (156,27,3);
INSERT INTO ejercicio VALUES (157,12,13,'dictado','Escribe lo que escuchas',27);
INSERT INTO ejercicio VALUES (158,12,14,'dictado','Escribe lo que escuchas',24);
INSERT INTO ejercicio VALUES (159,12,15,'escribir','Escribe «Té» en otomí',28);
INSERT INTO ejercicio VALUES (160,12,16,'escribir','Escribe «Mano» en otomí',25);
INSERT INTO ejercicio VALUES (161,13,1,'elegir_otomi','¿Cuál de estos es «Mamá»?',31);
INSERT INTO ejercicio_opcion VALUES (161,31,1);
INSERT INTO ejercicio_opcion VALUES (161,30,2);
INSERT INTO ejercicio_opcion VALUES (161,29,3);
INSERT INTO ejercicio VALUES (162,13,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (162,29,1);
INSERT INTO ejercicio_opcion VALUES (162,30,2);
INSERT INTO ejercicio_opcion VALUES (162,31,3);
INSERT INTO ejercicio VALUES (163,13,3,'elegir_otomi','¿Cuál de estos es «Hola»?',29);
INSERT INTO ejercicio_opcion VALUES (163,29,1);
INSERT INTO ejercicio_opcion VALUES (163,30,2);
INSERT INTO ejercicio_opcion VALUES (163,31,3);
INSERT INTO ejercicio VALUES (164,13,4,'elegir_espanol','¿Qué significa «Me»?',31);
INSERT INTO ejercicio_opcion VALUES (164,30,1);
INSERT INTO ejercicio_opcion VALUES (164,29,2);
INSERT INTO ejercicio_opcion VALUES (164,31,3);
INSERT INTO ejercicio VALUES (165,13,5,'escuchar','Toca lo que escuchas',30);
INSERT INTO ejercicio_opcion VALUES (165,29,1);
INSERT INTO ejercicio_opcion VALUES (165,30,2);
INSERT INTO ejercicio_opcion VALUES (165,31,3);
INSERT INTO ejercicio VALUES (166,13,6,'elegir_otomi','¿Cuál de estos es «Buenos días»?',30);
INSERT INTO ejercicio_opcion VALUES (166,30,1);
INSERT INTO ejercicio_opcion VALUES (166,31,2);
INSERT INTO ejercicio_opcion VALUES (166,29,3);
INSERT INTO ejercicio VALUES (167,13,7,'escuchar','Toca lo que escuchas',29);
INSERT INTO ejercicio_opcion VALUES (167,29,1);
INSERT INTO ejercicio_opcion VALUES (167,30,2);
INSERT INTO ejercicio_opcion VALUES (167,31,3);
INSERT INTO ejercicio VALUES (168,13,8,'escribir','Escribe «Buenos días» en otomí',30);
INSERT INTO ejercicio VALUES (169,13,9,'elegir_espanol','¿Qué significa «Juari»?',30);
INSERT INTO ejercicio_opcion VALUES (169,30,1);
INSERT INTO ejercicio_opcion VALUES (169,31,2);
INSERT INTO ejercicio_opcion VALUES (169,29,3);
INSERT INTO ejercicio VALUES (170,13,10,'escuchar','Toca lo que escuchas',31);
INSERT INTO ejercicio_opcion VALUES (170,30,1);
INSERT INTO ejercicio_opcion VALUES (170,31,2);
INSERT INTO ejercicio_opcion VALUES (170,29,3);
INSERT INTO ejercicio VALUES (171,13,11,'escribir','Escribe «Mamá» en otomí',31);
INSERT INTO ejercicio VALUES (172,14,1,'escuchar','Toca lo que escuchas',30);
INSERT INTO ejercicio_opcion VALUES (172,30,1);
INSERT INTO ejercicio_opcion VALUES (172,29,2);
INSERT INTO ejercicio_opcion VALUES (172,31,3);
INSERT INTO ejercicio VALUES (173,14,2,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (173,30,1);
INSERT INTO ejercicio_opcion VALUES (173,31,2);
INSERT INTO ejercicio_opcion VALUES (173,29,3);
INSERT INTO ejercicio VALUES (174,14,3,'escuchar','Toca lo que escuchas',29);
INSERT INTO ejercicio_opcion VALUES (174,30,1);
INSERT INTO ejercicio_opcion VALUES (174,31,2);
INSERT INTO ejercicio_opcion VALUES (174,29,3);
INSERT INTO ejercicio VALUES (175,14,4,'parejas','Une cada palabra con su significado',NULL);
INSERT INTO ejercicio_opcion VALUES (175,30,1);
INSERT INTO ejercicio_opcion VALUES (175,31,2);
INSERT INTO ejercicio_opcion VALUES (175,29,3);
INSERT INTO ejercicio VALUES (176,14,5,'elegir_espanol','¿Qué significa «Juari»?',30);
INSERT INTO ejercicio_opcion VALUES (176,30,1);
INSERT INTO ejercicio_opcion VALUES (176,31,2);
INSERT INTO ejercicio_opcion VALUES (176,29,3);
INSERT INTO ejercicio VALUES (177,14,6,'escuchar','Toca lo que escuchas',31);
INSERT INTO ejercicio_opcion VALUES (177,30,1);
INSERT INTO ejercicio_opcion VALUES (177,29,2);
INSERT INTO ejercicio_opcion VALUES (177,31,3);
INSERT INTO ejercicio VALUES (178,14,7,'elegir_espanol','¿Qué significa «Jaxia»?',29);
INSERT INTO ejercicio_opcion VALUES (178,30,1);
INSERT INTO ejercicio_opcion VALUES (178,29,2);
INSERT INTO ejercicio_opcion VALUES (178,31,3);
INSERT INTO ejercicio VALUES (179,14,8,'elegir_espanol','¿Qué significa «Me»?',31);
INSERT INTO ejercicio_opcion VALUES (179,30,1);
INSERT INTO ejercicio_opcion VALUES (179,29,2);
INSERT INTO ejercicio_opcion VALUES (179,31,3);
INSERT INTO ejercicio VALUES (180,14,9,'dictado','Escribe lo que escuchas',30);
INSERT INTO ejercicio VALUES (181,14,10,'dictado','Escribe lo que escuchas',31);
INSERT INTO ejercicio VALUES (182,14,11,'dictado','Escribe lo que escuchas',29);

INSERT INTO logro VALUES (1,'primera','Primer paso','Completa tu primera lección','🌱');
INSERT INTO logro VALUES (2,'racha3','Constante','Llega a 3 días de racha','🔥');
INSERT INTO logro VALUES (3,'racha7','Una semana','Llega a 7 días de racha','🏅');
INSERT INTO logro VALUES (4,'xp100','100 puntos','Junta 100 XP','⭐');
INSERT INTO logro VALUES (5,'xp500','500 puntos','Junta 500 XP','🌟');
INSERT INTO logro VALUES (6,'perfecta','Sin errores','Termina una lección sin equivocarte','🎯');
INSERT INTO logro VALUES (7,'unidad1','Maestro de colores','Termina la unidad de Colores','🎨');
INSERT INTO logro VALUES (8,'jugador','A jugar','Termina una partida en Juegos','🎮');
INSERT INTO logro VALUES (9,'curso','Curso completo','Termina todas las lecciones','🏆');
