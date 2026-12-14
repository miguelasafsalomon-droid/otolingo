<?php
require_once __DIR__ . '/_base.php';
$juego = (string)($_GET['juego'] ?? '');
if (!in_array($juego, ['memorama', 'sopa', 'escucha'], true)) responder(false, 'Juego no válido.');
$f = consulta($db, 'SELECT u.nombre, MAX(p.puntos) puntos FROM partida_juego p JOIN usuario u USING (id_usuario) WHERE p.juego = ? GROUP BY p.id_usuario ORDER BY puntos DESC LIMIT 5', 's', [$juego]);
responder(true, '', ['ranking' => $f]);
