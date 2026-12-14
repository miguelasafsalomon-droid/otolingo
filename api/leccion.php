<?php
require_once __DIR__ . '/_base.php';
$id = exigir_login();
$idl = (int)($_GET['id'] ?? 0);
$l = consulta($db, 'SELECT l.id_leccion, l.id_unidad, l.orden, l.titulo, l.tipo, l.xp, u.titulo AS unidad, u.color FROM leccion l JOIN unidad u USING (id_unidad) WHERE l.id_leccion = ?', 'i', [$idl]);
if (!$l) responder(false, 'Esa lección no existe.', [], 404);
$l = $l[0];

// ¿está desbloqueada? (la primera, o la anterior ya completada)
$prev = consulta($db, 'SELECT id_leccion FROM leccion WHERE orden < ? ORDER BY orden DESC LIMIT 1', 'i', [(int)$l['orden']]);
if ($prev && !consulta($db, 'SELECT 1 FROM leccion_completada WHERE id_usuario = ? AND id_leccion = ?', 'ii', [$id, $prev[0]['id_leccion']]))
    responder(false, 'Termina la lección anterior para abrir esta.', [], 403);

$tarjetas = [];  // todas las tarjetas que aparecen (para no repetir datos)
$leer = function (array $f) use (&$tarjetas) { $tarjetas[(int)$f['id_tarjeta']] = tarjeta_json($f); return (int)$f['id_tarjeta']; };

$estudio = [];
foreach (consulta($db, 'SELECT t.* FROM leccion_tarjeta lt JOIN tarjeta t USING (id_tarjeta) WHERE lt.id_leccion = ? ORDER BY lt.orden', 'i', [$idl]) as $t) $estudio[] = $leer($t);

$ejercicios = [];
foreach (consulta($db, 'SELECT id_ejercicio, tipo, pregunta, id_tarjeta FROM ejercicio WHERE id_leccion = ? ORDER BY orden', 'i', [$idl]) as $e) {
    $ops = [];
    foreach (consulta($db, 'SELECT t.* FROM ejercicio_opcion eo JOIN tarjeta t USING (id_tarjeta) WHERE eo.id_ejercicio = ? ORDER BY eo.orden', 'i', [(int)$e['id_ejercicio']]) as $t) $ops[] = $leer($t);
    if ($e['id_tarjeta']) { $t = consulta($db, 'SELECT * FROM tarjeta WHERE id_tarjeta = ?', 'i', [(int)$e['id_tarjeta']])[0]; $leer($t);
        $extra = ['variantes' => $t['variantes'] ? explode('|', $t['variantes']) : []]; } else $extra = ['variantes' => []];
    $ejercicios[] = array_merge(['id' => (int)$e['id_ejercicio'], 'tipo' => $e['tipo'], 'pregunta' => $e['pregunta'],
        'respuesta' => $e['id_tarjeta'] ? (int)$e['id_tarjeta'] : null, 'opciones' => $ops], $extra);
}
responder(true, '', ['leccion' => ['id' => (int)$l['id_leccion'], 'titulo' => $l['titulo'], 'tipo' => $l['tipo'], 'xp' => (int)$l['xp'],
    'unidad' => $l['unidad'], 'color' => $l['color']], 'estudio' => $estudio, 'ejercicios' => $ejercicios, 'tarjetas' => $tarjetas]);
