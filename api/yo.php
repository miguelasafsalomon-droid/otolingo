<?php
require_once __DIR__ . '/_base.php';
if (empty($_SESSION['id_usuario'])) responder(true, '', ['autenticado' => false]);
$id = (int)$_SESSION['id_usuario'];
$u = consulta($db, 'SELECT u.nombre, u.foto, p.experiencia, p.racha, p.ultima_actividad FROM usuario u LEFT JOIN progreso p ON p.id_usuario = u.id_usuario WHERE u.id_usuario = ?', 'i', [$id]);
if (!$u) { $_SESSION = []; responder(true, '', ['autenticado' => false]); }
$u = $u[0];
responder(true, '', ['autenticado' => true, 'nombre' => $u['nombre'], 'foto' => $u['foto'],
    'xp' => (int)$u['experiencia'], 'racha' => racha_vigente((int)$u['racha'], $u['ultima_actividad']),
    'activo_hoy' => $u['ultima_actividad'] === date('Y-m-d')]);
