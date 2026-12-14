<?php
require_once __DIR__ . '/_base.php';
$id = exigir_login();
$d = entrada();
$juego = (string)($d['juego'] ?? '');
if (!in_array($juego, ['memorama', 'sopa', 'escucha'], true)) responder(false, 'Juego no válido.');
$puntos = max(0, min(2000, (int)($d['puntos'] ?? 0))); $aciertos = max(0, min(100, (int)($d['aciertos'] ?? 0))); $seg = max(0, min(36000, (int)($d['segundos'] ?? 0)));
ejecutar($db, 'INSERT INTO partida_juego (id_usuario,juego,puntos,aciertos,segundos) VALUES (?,?,?,?,?)', 'isiii', [$id, $juego, $puntos, $aciertos, $seg]);
$xp = $seg >= 8 ? min(20, $aciertos * 2) : 0;           // los juegos también dan algo de XP
if ($xp > 0) { registrar_actividad($db, $id); ejecutar($db, 'UPDATE progreso SET experiencia = experiencia + ? WHERE id_usuario = ?', 'ii', [$xp, $id]); }
$nuevos = []; dar_logro($db, $id, 'jugador', $nuevos);
responder(true, 'Partida guardada', ['xp' => $xp, 'logros' => $nuevos]);
