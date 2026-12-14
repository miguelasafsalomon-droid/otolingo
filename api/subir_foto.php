<?php
require_once __DIR__ . '/_base.php';
$id = exigir_login();
$dir = __DIR__ . '/../uploads/perfiles/';
if (!is_dir($dir)) mkdir($dir, 0775, true);
$anterior = consulta($db, 'SELECT foto FROM usuario WHERE id_usuario = ?', 'i', [$id])[0]['foto'] ?? null;
$borrar = function () use ($anterior, $dir) { if ($anterior && is_file($dir . basename($anterior))) @unlink($dir . basename($anterior)); };

if (($_POST['accion'] ?? '') === 'quitar') {
    $borrar(); ejecutar($db, 'UPDATE usuario SET foto = NULL WHERE id_usuario = ?', 'i', [$id]);
    responder(true, 'Foto eliminada', ['foto' => null]);
}
if (empty($_FILES['foto']) || $_FILES['foto']['error'] !== UPLOAD_ERR_OK) responder(false, 'No se pudo recibir la imagen.');
$f = $_FILES['foto'];
if ($f['size'] > 3 * 1024 * 1024) responder(false, 'La imagen pesa más de 3 MB.');
$info = @getimagesize($f['tmp_name']);
$ext = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp'][$info['mime'] ?? ''] ?? null;
if (!$ext) responder(false, 'Usa una imagen JPG, PNG o WEBP.');
$nombre = 'u' . $id . '_' . bin2hex(random_bytes(6)) . '.' . $ext;
if (!move_uploaded_file($f['tmp_name'], $dir . $nombre)) responder(false, 'No se pudo guardar la imagen.');
$borrar();
ejecutar($db, 'UPDATE usuario SET foto = ? WHERE id_usuario = ?', 'si', ['uploads/perfiles/' . $nombre, $id]);
responder(true, 'Foto actualizada', ['foto' => 'uploads/perfiles/' . $nombre]);
