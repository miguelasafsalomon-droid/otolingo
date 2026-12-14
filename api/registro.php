<?php
require_once __DIR__ . '/_base.php';
$d = entrada();
$nombre = trim((string)($d['nombre'] ?? '')); $email = trim((string)($d['email'] ?? ''));
$pass = (string)($d['contrasena'] ?? ''); $nac = (string)($d['fecha_nac'] ?? '');
$pais = trim((string)($d['pais'] ?? '')); $nivel = filter_var($d['nivel'] ?? 1, FILTER_VALIDATE_INT);

if (!preg_match("/^[\p{L}]+(?:[ '-][\p{L}]+)*$/u", $nombre) || mb_strlen($nombre) < 2 || mb_strlen($nombre) > 30)
    responder(false, 'El nombre debe tener de 2 a 30 letras.');
if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 100) responder(false, 'El correo no es válido.');
if (strlen($pass) < 8 || strlen($pass) > 64 || !preg_match('/[A-Z]/', $pass) || !preg_match('/[a-z]/', $pass) || !preg_match('/[0-9]/', $pass) || !preg_match('/[^A-Za-z0-9]/', $pass))
    responder(false, 'La contraseña necesita 8 a 64 caracteres, con mayúscula, minúscula, número y símbolo.');
$f = DateTime::createFromFormat('!Y-m-d', $nac);
if (!$f || $f->format('Y-m-d') !== $nac || $nac > date('Y-m-d', strtotime('-5 years')) || $nac < '1900-01-01')
    responder(false, 'Escribe una fecha de nacimiento válida.');
if ($pais === '' || mb_strlen($pais) > 50) responder(false, 'Selecciona un país.');
if ($nivel === false || $nivel < 1 || $nivel > 5) responder(false, 'Selecciona tu nivel.');

if (consulta($db, 'SELECT 1 FROM usuario WHERE email = ?', 's', [$email])) responder(false, 'Ese correo ya está registrado.', [], 409);

$db->begin_transaction();
$id = ejecutar($db, 'INSERT INTO usuario (nombre,email,contrasena,fecha_registro,fecha_nac,pais,nivel) VALUES (?,?,?,?,?,?,?)', 'ssssssi',
    [$nombre, $email, password_hash($pass, PASSWORD_DEFAULT), date('Y-m-d'), $nac, $pais, $nivel]);
ejecutar($db, 'INSERT INTO progreso (id_usuario) VALUES (?)', 'i', [$id]);
$db->commit();
responder(true, 'Cuenta creada. Ya puedes iniciar sesión.');
