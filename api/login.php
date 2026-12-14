<?php
require_once __DIR__ . '/_base.php';
$d = entrada();
$email = trim((string)($d['email'] ?? '')); $pass = (string)($d['contrasena'] ?? '');
$u = consulta($db, 'SELECT id_usuario, nombre, contrasena FROM usuario WHERE email = ?', 's', [$email]);
if (!$u || !password_verify($pass, $u[0]['contrasena'])) responder(false, 'Correo o contraseña incorrectos.', [], 401);
session_regenerate_id(true);
$_SESSION['id_usuario'] = (int)$u[0]['id_usuario'];
$_SESSION['nombre'] = $u[0]['nombre'];
responder(true, 'Bienvenido', ['nombre' => $u[0]['nombre']]);
