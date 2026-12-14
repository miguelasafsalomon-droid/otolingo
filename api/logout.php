<?php
require_once __DIR__ . '/_base.php';
$_SESSION = [];
session_destroy();
responder(true, 'Sesión cerrada');
