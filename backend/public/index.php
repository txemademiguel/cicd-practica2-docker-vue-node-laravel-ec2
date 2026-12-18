<?php
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

$db_pass = getenv('DB_PASSWORD') ?: '';
if (empty($db_pass) && file_exists('/run/secrets/db_password')) {
    $db_pass = trim(file_get_contents('/run/secrets/db_password'));
}
if (empty($db_pass)) {
    $db_pass = 'usuario_pass';
}

$db_host = getenv('DB_HOST') ?: 'db_mysql';
$db_name = getenv('DB_DATABASE') ?: 'daw_tienda';
$db_user = getenv('DB_USERNAME') ?: 'usuario_daw';

header('Content-Type: application/json; charset=utf-8');

try {
    $pdo = new PDO("mysql:host={$db_host};dbname={$db_name};charset=utf8mb4", $db_user, $db_pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
    ]);

    $method = $_SERVER['REQUEST_METHOD'];

    if ($method === 'GET') {
        $stmt = $pdo->query('SELECT * FROM productos ORDER BY id DESC');
        echo json_encode($stmt->fetchAll() ?: [], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
        exit;
    }

    if ($method === 'POST') {
        $input = json_decode(file_get_contents('php://input'), true) ?: $_POST;
        $nombre = trim($input['nombre'] ?? '');
        $precio = floatval($input['precio'] ?? 0);
        $stock  = intval($input['stock'] ?? 0);

        if (!empty($nombre) && $precio > 0) {
            $stmt = $pdo->prepare("INSERT INTO productos (nombre, precio, stock) VALUES (:nombre, :precio, :stock)");
            $stmt->execute([':nombre' => $nombre, ':precio' => $precio, ':stock' => $stock]);
            echo json_encode(['status' => 'success', 'message' => 'Producto creado'], JSON_UNESCAPED_UNICODE);
        } else {
            http_response_code(400);
            echo json_encode(['status' => 'error', 'message' => 'Datos inválidos'], JSON_UNESCAPED_UNICODE);
        }
        exit;
    }

    if ($method === 'DELETE') {
        $id = intval($_GET['id'] ?? 0);
        if ($id > 0) {
            $stmt = $pdo->prepare("DELETE FROM productos WHERE id = :id");
            $stmt->execute([':id' => $id]);
            echo json_encode(['status' => 'success', 'message' => 'Producto eliminado'], JSON_UNESCAPED_UNICODE);
        } else {
            http_response_code(400);
            echo json_encode(['status' => 'error', 'message' => 'ID inválido'], JSON_UNESCAPED_UNICODE);
        }
        exit;
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['status' => 'error', 'message' => 'Error MySQL: ' . $e->getMessage()], JSON_UNESCAPED_UNICODE);
}
