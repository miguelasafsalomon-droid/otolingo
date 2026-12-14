<?php
// Utilidades compartidas por todos los endpoints de /api
require_once __DIR__ . '/../config/db.php';
date_default_timezone_set(ZONA_HORARIA);
session_set_cookie_params(['httponly' => true, 'samesite' => 'Lax']);
session_start();
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

set_exception_handler(function ($e) {
    http_response_code(500);
    echo json_encode(['ok' => false, 'mensaje' => 'Error del servidor. Revisa que MySQL esté encendido y que importaste database/otolingo.sql.']);
    error_log('[otolingo] ' . $e->getMessage());
    exit;
});

$db = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
$db->set_charset('utf8mb4');

function responder(bool $ok, string $mensaje = '', array $extra = [], int $codigo = 200): void {
    http_response_code($codigo);
    echo json_encode(array_merge(['ok' => $ok, 'mensaje' => $mensaje], $extra), JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

// Los POST deben ser JSON: un formulario de otro sitio no puede enviar este tipo de contenido (protege contra CSRF)
function entrada(): array {
    if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') responder(false, 'Método no permitido', [], 405);
    if (stripos($_SERVER['CONTENT_TYPE'] ?? '', 'application/json') !== 0) responder(false, 'Formato no válido', [], 415);
    $d = json_decode(file_get_contents('php://input'), true);
    if (!is_array($d)) responder(false, 'No se recibieron datos', [], 400);
    return $d;
}

function exigir_login(): int {
    if (empty($_SESSION['id_usuario'])) responder(false, 'Inicia sesión para continuar', ['sesion' => false], 401);
    return (int)$_SESSION['id_usuario'];
}

function consulta(mysqli $db, string $sql, string $tipos = '', array $params = []): array {
    $s = $db->prepare($sql);
    if ($tipos !== '') $s->bind_param($tipos, ...$params);
    $s->execute();
    $r = $s->get_result();
    $filas = $r ? $r->fetch_all(MYSQLI_ASSOC) : [];
    $s->close();
    return $filas;
}
function ejecutar(mysqli $db, string $sql, string $tipos = '', array $params = []): int {
    $s = $db->prepare($sql);
    if ($tipos !== '') $s->bind_param($tipos, ...$params);
    $s->execute();
    $id = $s->insert_id;
    $s->close();
    return $id;
}

// Minúsculas, apóstrofos unificados y sin espacios extra
function limpiar(string $t): string {
    $t = mb_strtolower(trim($t), 'UTF-8');
    $t = str_replace(['’', '‘', '`', '´', 'ʼ'], "'", $t);
    return preg_replace('/\s+/u', ' ', $t);
}
// Además quita acentos y diéresis (ä→a, ë→e): se acepta como correcto aunque falten
function sin_marcas(string $t): string {
    $t = limpiar($t);
    if (class_exists('Normalizer')) {
        $t = Normalizer::normalize($t, Normalizer::FORM_D);
        return preg_replace('/\p{Mn}/u', '', $t);
    }
    return strtr($t, ['á'=>'a','é'=>'e','í'=>'i','ó'=>'o','ú'=>'u','ä'=>'a','ë'=>'e','ï'=>'i','ö'=>'o','ü'=>'u']);
}
function respuesta_valida(array $tarjeta, string $texto): bool {
    $dada = sin_marcas($texto);
    if ($dada === '') return false;
    $validas = array_merge([$tarjeta['otomi']], $tarjeta['variantes'] !== null && $tarjeta['variantes'] !== '' ? explode('|', $tarjeta['variantes']) : []);
    foreach ($validas as $v) if (sin_marcas($v) === $dada) return true;
    return false;
}

function tarjeta_json(array $t): array {
    return [
        'id' => (int)$t['id_tarjeta'], 'espanol' => $t['espanol'], 'otomi' => $t['otomi'],
        'emoji' => $t['emoji'], 'color' => $t['color'], 'imagen' => $t['imagen'],
        'audio' => $t['audio'], 'audio_tipo' => $t['audio_tipo'],
    ];
}

// ---- Racha diaria ----
function registrar_actividad(mysqli $db, int $idUsuario): array {
    ejecutar($db, 'INSERT IGNORE INTO progreso (id_usuario) VALUES (?)', 'i', [$idUsuario]);
    $f = consulta($db, 'SELECT racha, mejor_racha, ultima_actividad FROM progreso WHERE id_usuario = ?', 'i', [$idUsuario])[0];
    $hoy = date('Y-m-d'); $ayer = date('Y-m-d', strtotime('-1 day'));
    $racha = (int)$f['racha'];
    if ($f['ultima_actividad'] === $hoy) return ['racha' => $racha, 'nuevo_dia' => false];
    $racha = ($f['ultima_actividad'] === $ayer) ? $racha + 1 : 1;
    $mejor = max($racha, (int)$f['mejor_racha']);
    ejecutar($db, 'UPDATE progreso SET racha = ?, mejor_racha = ?, ultima_actividad = ? WHERE id_usuario = ?', 'iisi', [$racha, $mejor, $hoy, $idUsuario]);
    return ['racha' => $racha, 'nuevo_dia' => true];
}
function racha_vigente(int $racha, ?string $ultima): int {
    if (!$ultima) return 0;
    return ($ultima >= date('Y-m-d', strtotime('-1 day'))) ? $racha : 0;
}

function dar_logro(mysqli $db, int $idUsuario, string $codigo, array &$nuevos): void {
    $l = consulta($db, 'SELECT id_logro, titulo, descripcion, emoji FROM logro WHERE codigo = ?', 's', [$codigo]);
    if (!$l) return;
    $ya = consulta($db, 'SELECT 1 FROM usuario_logro WHERE id_usuario = ? AND id_logro = ?', 'ii', [$idUsuario, $l[0]['id_logro']]);
    if ($ya) return;
    ejecutar($db, 'INSERT INTO usuario_logro (id_usuario, id_logro, fecha) VALUES (?,?,?)', 'iis', [$idUsuario, $l[0]['id_logro'], date('Y-m-d')]);
    $nuevos[] = ['codigo' => $codigo, 'titulo' => $l[0]['titulo'], 'descripcion' => $l[0]['descripcion'], 'emoji' => $l[0]['emoji']];
}
