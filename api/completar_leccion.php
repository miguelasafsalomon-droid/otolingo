<?php
require_once __DIR__ . '/_base.php';
$id = exigir_login();
$d = entrada();
$idl = (int)($d['id_leccion'] ?? 0);
$seg = max(0, (int)($d['segundos'] ?? 0));
$resp = is_array($d['respuestas'] ?? null) ? $d['respuestas'] : [];

$l = consulta($db, 'SELECT id_leccion, id_unidad, orden, xp FROM leccion WHERE id_leccion = ?', 'i', [$idl]);
if (!$l) responder(false, 'Lección no válida.', [], 404);
$l = $l[0];
$prev = consulta($db, 'SELECT id_leccion FROM leccion WHERE orden < ? ORDER BY orden DESC LIMIT 1', 'i', [(int)$l['orden']]);
if ($prev && !consulta($db, 'SELECT 1 FROM leccion_completada WHERE id_usuario = ? AND id_leccion = ?', 'ii', [$id, $prev[0]['id_leccion']]))
    responder(false, 'Esa lección todavía está bloqueada.', [], 403);

// Los ejercicios y sus tarjetas se leen de la base de datos: el navegador no decide qué es correcto
$ejercicios = [];
foreach (consulta($db, 'SELECT e.id_ejercicio, e.tipo, e.id_tarjeta, t.otomi, t.variantes FROM ejercicio e LEFT JOIN tarjeta t USING (id_tarjeta) WHERE e.id_leccion = ?', 'i', [$idl]) as $e)
    $ejercicios[(int)$e['id_ejercicio']] = $e;
$recibidas = [];
foreach ($resp as $r) {
    $eid = (int)($r['id_ejercicio'] ?? 0);
    if (isset($ejercicios[$eid]) && !isset($recibidas[$eid])) $recibidas[$eid] = mb_substr(trim((string)($r['respuesta'] ?? '')), 0, 80);
}
if (count($recibidas) !== count($ejercicios)) responder(false, 'Faltan respuestas de la lección.', [], 400);
if ($seg < 15) responder(false, 'La lección se terminó demasiado rápido para sumar puntos.', [], 400);

$errores = 0; $filas = [];
foreach ($ejercicios as $eid => $e) {
    $dada = $recibidas[$eid];
    if (in_array($e['tipo'], ['escribir', 'dictado'], true)) $ok = respuesta_valida($e, $dada);
    elseif ($e['tipo'] === 'parejas') $ok = ($dada === 'errores:0');
    else $ok = ($dada === (string)$e['id_tarjeta']);
    if (!$ok) $errores++;
    $correcta = $e['otomi'] ?? '(parejas)';
    $filas[] = [$eid, $dada, $correcta, $ok ? 1 : 0];
}
if ($errores >= 5) responder(false, 'Te quedaste sin vidas. ¡Inténtalo otra vez!', ['sin_vidas' => true], 200);

$db->begin_transaction();
foreach ($filas as $f)
    ejecutar($db, 'INSERT INTO respuesta_usuario (id_usuario,id_ejercicio,respuesta_usuario,respuesta_correcta,es_correcta) VALUES (?,?,?,?,?)', 'iissi', [$id, $f[0], $f[1], $f[2], $f[3]]);

$previa = consulta($db, 'SELECT mejor_errores FROM leccion_completada WHERE id_usuario = ? AND id_leccion = ?', 'ii', [$id, $idl]);
$primera = !$previa;
$xp = $primera ? (int)$l['xp'] + ($errores === 0 ? 5 : 0) : intdiv((int)$l['xp'], 2);
ejecutar($db, 'INSERT INTO leccion_completada (id_usuario,id_leccion,mejor_errores,veces,xp_total,fecha) VALUES (?,?,?,1,?,?)
  ON DUPLICATE KEY UPDATE veces = veces + 1, mejor_errores = LEAST(mejor_errores, VALUES(mejor_errores)), xp_total = xp_total + VALUES(xp_total), fecha = VALUES(fecha)',
  'iiiis', [$id, $idl, $errores, $xp, date('Y-m-d')]);

$racha = registrar_actividad($db, $id);
$total = (int)consulta($db, 'SELECT COUNT(*) n FROM leccion')[0]['n'];
$hechas = (int)consulta($db, 'SELECT COUNT(*) n FROM leccion_completada WHERE id_usuario = ?', 'i', [$id])[0]['n'];
$porc = $total ? round($hechas * 100 / $total, 2) : 0;
ejecutar($db, 'UPDATE progreso SET experiencia = experiencia + ?, porcentaje = ? WHERE id_usuario = ?', 'idi', [$xp, $porc, $id]);
$xpTotal = (int)consulta($db, 'SELECT experiencia FROM progreso WHERE id_usuario = ?', 'i', [$id])[0]['experiencia'];

$nuevos = [];
dar_logro($db, $id, 'primera', $nuevos);
if ($racha['racha'] >= 3) dar_logro($db, $id, 'racha3', $nuevos);
if ($racha['racha'] >= 7) dar_logro($db, $id, 'racha7', $nuevos);
if ($xpTotal >= 100) dar_logro($db, $id, 'xp100', $nuevos);
if ($xpTotal >= 500) dar_logro($db, $id, 'xp500', $nuevos);
if ($errores === 0) dar_logro($db, $id, 'perfecta', $nuevos);
$faltaU = consulta($db, 'SELECT COUNT(*) n FROM leccion l WHERE l.id_unidad = 1 AND NOT EXISTS (SELECT 1 FROM leccion_completada c WHERE c.id_leccion = l.id_leccion AND c.id_usuario = ?)', 'i', [$id])[0]['n'];
if ((int)$faltaU === 0) dar_logro($db, $id, 'unidad1', $nuevos);
if ($hechas >= $total) dar_logro($db, $id, 'curso', $nuevos);
$db->commit();

responder(true, 'Lección completada', ['xp' => $xp, 'experiencia' => $xpTotal, 'errores' => $errores, 'racha' => $racha['racha'],
    'nuevo_dia' => $racha['nuevo_dia'], 'porcentaje' => $porc, 'primera_vez' => $primera, 'logros' => $nuevos]);
