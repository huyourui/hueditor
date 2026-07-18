<?php
/**
 * HuEditor 通用文件上传接口示例
 * 说明：本文件为演示用 PHP 后端，实际生产环境请按需接入 OSS / CDN / 私有存储。
 * 约定：
 *   - 请求方式：POST
 *   - 表单字段：file
 *   - 可选请求头：Authorization: Bearer {token}
 *   - 成功响应：{ "code": 0, "data": { "url": "...", "name": "...", "size": 1234 } }
 *   - 失败响应：{ "code": 1, "message": "错误说明" }
 */

// 设置响应头
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Authorization, Content-Type');

// OPTIONS 预检请求直接返回
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

// 简单的 Token 校验（生产环境请替换为更安全的鉴权逻辑）
$validToken = 'your-secret-token'; // 如需关闭校验，可设为空字符串
$headers = getallheaders();
$authHeader = isset($headers['Authorization']) ? $headers['Authorization'] : '';
if ($validToken && !preg_match('/Bearer\s+(.+)/i', $authHeader, $matches)) {
    echo json_encode(['code' => 401, 'message' => '缺少 Authorization Token']);
    exit;
}
if ($validToken && trim($matches[1]) !== $validToken) {
    echo json_encode(['code' => 403, 'message' => 'Token 无效']);
    exit;
}

// 检查上传文件
if (!isset($_FILES['file']) || $_FILES['file']['error'] !== UPLOAD_ERR_OK) {
    $err = $_FILES['file']['error'] ?? '未收到文件';
    echo json_encode(['code' => 1, 'message' => '上传失败，错误码：' . $err]);
    exit;
}

$file = $_FILES['file'];
$name = basename($file['name']);
$tmpPath = $file['tmp_name'];
$size = $file['size'];
$ext = strtolower(pathinfo($name, PATHINFO_EXTENSION));

// 允许的文件白名单（与前端默认配置保持一致）
$allowed = ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'pdf', 'doc', 'docx', 'xlsx', 'zip', 'txt'];
if (!in_array($ext, $allowed, true)) {
    echo json_encode(['code' => 2, 'message' => '不支持的文件格式：' . $ext]);
    exit;
}

// 上传目录（请确保该目录存在且 Web 服务器可写）
$uploadDir = __DIR__ . '/uploads/' . date('Ymd') . '/';
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0777, true);
}

// 生成唯一文件名，防止覆盖
$saveName = uniqid() . '_' . preg_replace('/[^a-zA-Z0-9._\-\x{4e00}-\x{9fa5}]/u', '_', $name);
$savePath = $uploadDir . $saveName;

// 保存文件
if (!move_uploaded_file($tmpPath, $savePath)) {
    echo json_encode(['code' => 3, 'message' => '文件保存失败']);
    exit;
}

// 构建访问 URL（示例使用相对路径，生产环境请使用完整域名）
$scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
$host = $_SERVER['HTTP_HOST'];
$basePath = dirname($_SERVER['REQUEST_URI']);
$url = $scheme . '://' . $host . rtrim($basePath, '/') . '/uploads/' . date('Ymd') . '/' . $saveName;

// 返回标准成功响应
echo json_encode([
    'code' => 0,
    'message' => '上传成功',
    'data' => [
        'url' => $url,
        'name' => $name,
        'size' => $size,
        'ext' => $ext
    ]
]);
