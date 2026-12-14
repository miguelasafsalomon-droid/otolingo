<?php
require_once __DIR__ . '/_base.php';
$id = exigir_login();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {            // editar datos
    $d = entrada();
    $nombre = trim((string)($d['nombre'] ?? '')); $pais = trim((string)($d['pais'] ?? '')); $nivel = filter_var($d['nivel'] ?? 1, FILTER_VALIDATE_INT);
    if (!preg_match("/^[\p{L}]+(?:[ '-][\p{L}]+)*$/u", $nombre) || mb_strlen($nombre) < 2 || mb_strlen($nombre) > 30) responder(false, 'El nombre debe tener de 2 a 30 letras.');
    if ($pais === '' || mb_strlen($pais) > 50) responder(false, 'Selecciona un país.');
    if ($nivel === false || $nivel < 1 || $nivel > 5) responder(false, 'Selecciona tu nivel.');
    ejecutar($db, 'UPDATE usuario SET nombre = ?, pais = ?, nivel = ? WHERE id_usuario = ?', 'ssii', [$nombre, $pais, $nivel, $id]);
    $_SESSION['nombre'] = $nombre;
    responder(true, 'Perfil actualizado');
}

$u = consulta($db, 'SELECT u.nombre,u.email,u.pais,u.nivel,u.fecha_nac,u.fecha_registro,u.foto,p.experiencia,p.racha,p.mejor_racha,p.porcentaje,p.ultima_actividad
                    FROM usuario u LEFT JOIN progreso p ON p.id_usuario = u.id_usuario WHERE u.id_usuario = ?', 'i', [$id])[0];
$logros = consulta($db, 'SELECT l.codigo,l.titulo,l.descripcion,l.emoji,ul.fecha FROM logro l LEFT JOIN usuario_logro ul ON ul.id_logro = l.id_logro AND ul.id_usuario = ? ORDER BY l.id_logro', 'i', [$id]);
$unidades = consulta($db, 'SELECT u.id_unidad id, u.titulo, u.emoji, u.color, COUNT(l.id_leccion) total, COUNT(c.id_leccion) hechas
                           FROM unidad u JOIN leccion l ON l.id_unidad = u.id_unidad
                           LEFT JOIN leccion_completada c ON c.id_leccion = l.id_leccion AND c.id_usuario = ? GROUP BY u.id_unidad ORDER BY u.orden', 'i', [$id]);
$resp = consulta($db, 'SELECT COUNT(*) total, COALESCE(SUM(es_correcta),0) bien FROM respuesta_usuario WHERE id_usuario = ?', 'i', [$id])[0];
$palabras = (int)consulta($db, 'SELECT COUNT(DISTINCT lt.id_tarjeta) n FROM leccion_completada c JOIN leccion_tarjeta lt ON lt.id_leccion = c.id_leccion WHERE c.id_usuario = ?', 'i', [$id])[0]['n'];
$juegos = consulta($db, 'SELECT juego, COUNT(*) partidas, MAX(puntos) mejor FROM partida_juego WHERE id_usuario = ? GROUP BY juego', 'i', [$id]);
responder(true, '', ['usuario' => ['nombre' => $u['nombre'], 'email' => $u['email'], 'pais' => $u['pais'], 'nivel' => (int)$u['nivel'], 'fecha_nac' => $u['fecha_nac'],
    'desde' => $u['fecha_registro'], 'foto' => $u['foto']],
  'xp' => (int)$u['experiencia'], 'racha' => racha_vigente((int)$u['racha'], $u['ultima_actividad']), 'mejor_racha' => (int)$u['mejor_racha'],
  'porcentaje' => (float)$u['porcentaje'], 'precision' => $resp['total'] ? round($resp['bien'] * 100 / $resp['total']) : null,
  'palabras_vistas' => $palabras, 'logros' => $logros, 'unidades' => $unidades, 'juegos' => $juegos]);
