<?php
require_once __DIR__ . '/_base.php';
$id = exigir_login();
$hechas = [];
foreach (consulta($db, 'SELECT id_leccion, mejor_errores, veces FROM leccion_completada WHERE id_usuario = ?', 'i', [$id]) as $f)
    $hechas[(int)$f['id_leccion']] = ['errores' => (int)$f['mejor_errores'], 'veces' => (int)$f['veces']];

$unidades = [];
foreach (consulta($db, 'SELECT id_unidad, titulo, descripcion, emoji, color FROM unidad ORDER BY orden') as $u)
    $unidades[(int)$u['id_unidad']] = ['id' => (int)$u['id_unidad'], 'titulo' => $u['titulo'], 'descripcion' => $u['descripcion'],
        'emoji' => $u['emoji'], 'color' => $u['color'], 'lecciones' => [], 'palabras' => 0];
foreach (consulta($db, 'SELECT id_unidad, COUNT(*) n FROM tarjeta GROUP BY id_unidad') as $f) $unidades[(int)$f['id_unidad']]['palabras'] = (int)$f['n'];

$previaHecha = true; $total = 0; $completas = 0; $actual = null;
foreach (consulta($db, 'SELECT l.id_leccion, l.id_unidad, l.titulo, l.tipo, l.xp, (SELECT COUNT(*) FROM leccion_tarjeta lt WHERE lt.id_leccion = l.id_leccion) tarjetas FROM leccion l ORDER BY l.orden') as $l) {
    $lid = (int)$l['id_leccion']; $hecha = isset($hechas[$lid]);
    $estado = $hecha ? 'hecha' : ($previaHecha ? 'abierta' : 'bloqueada');
    if ($estado === 'abierta' && $actual === null) $actual = $lid;
    $unidades[(int)$l['id_unidad']]['lecciones'][] = ['id' => $lid, 'titulo' => $l['titulo'], 'tipo' => $l['tipo'], 'xp' => (int)$l['xp'],
        'tarjetas' => (int)$l['tarjetas'], 'estado' => $estado, 'errores' => $hecha ? $hechas[$lid]['errores'] : null];
    $previaHecha = $hecha; $total++; if ($hecha) $completas++;
}
$p = consulta($db, 'SELECT p.experiencia, p.racha, p.ultima_actividad, u.nombre FROM usuario u LEFT JOIN progreso p ON p.id_usuario = u.id_usuario WHERE u.id_usuario = ?', 'i', [$id])[0];
responder(true, '', ['nombre' => $p['nombre'], 'xp' => (int)$p['experiencia'], 'racha' => racha_vigente((int)$p['racha'], $p['ultima_actividad']),
    'activo_hoy' => $p['ultima_actividad'] === date('Y-m-d'), 'porcentaje' => $total ? round($completas * 100 / $total) : 0,
    'actual' => $actual, 'unidades' => array_values($unidades)]);
