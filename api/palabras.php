<?php
// Vocabulario con audio para los juegos (no requiere sesión)
require_once __DIR__ . '/_base.php';
$u = [];
foreach (consulta($db, 'SELECT id_unidad id, titulo FROM unidad ORDER BY orden') as $f) $u[] = ['id' => (int)$f['id'], 'titulo' => $f['titulo']];
$t = array_map(fn($f) => tarjeta_json($f) + ['unidad' => (int)$f['id_unidad']], consulta($db, 'SELECT * FROM tarjeta ORDER BY id_unidad, id_tarjeta'));
responder(true, '', ['unidades' => $u, 'palabras' => $t]);
