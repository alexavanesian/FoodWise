param([switch]$NoBrowser, [ValidateRange(1024,65535)][int]$Port = 47826)
$ErrorActionPreference = 'Stop'
$site = Join-Path $PSScriptRoot 'site'
if (!(Test-Path -LiteralPath $site)) {
    $site = Join-Path $PSScriptRoot '..\build\web'
}
if (!(Test-Path -LiteralPath (Join-Path $site 'main.dart.js'))) {
    throw 'Extract the entire classroom ZIP or run flutter build web --no-web-resources-cdn first.'
}
$root = (Resolve-Path -LiteralPath $site).Path

$url = "http://127.0.0.1:$port/"
$types = @{
    '.html' = 'text/html; charset=utf-8'
    '.js' = 'text/javascript; charset=utf-8'
    '.json' = 'application/json'
    '.wasm' = 'application/wasm'
    '.css' = 'text/css'
    '.png' = 'image/png'
    '.ttf' = 'font/ttf'
    '.otf' = 'font/otf'
    '.woff2' = 'font/woff2'
}
$server = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, $port)
try {
    try {
        $server.Start()
    } catch {
        throw "Cannot open $url. Close any previous FoodWise terminal and try again."
    }
    Write-Host "FoodWise is available at $url"
    Write-Host 'Keep this window open during the demo. Press Ctrl+C to stop.'
    if (!$NoBrowser) { Start-Process -FilePath $url }
    while ($true) {
        if (!$server.Pending()) { Start-Sleep -Milliseconds 30; continue }
        $client = $server.AcceptTcpClient()
        try {
            $client.ReceiveTimeout = 1500
            $client.SendTimeout = 10000
            $stream = $client.GetStream()
            $reader = [IO.StreamReader]::new($stream, [Text.Encoding]::ASCII)
            $line = $reader.ReadLine()
            if (!$line) { continue }
            $method, $target, $protocol = $line.Split(' ')
            while ($reader.ReadLine()) {}
            $name = [Uri]::UnescapeDataString(($target -split '\?')[0]).TrimStart('/')
            if (!$name) { $name = 'index.html' }
            $status = '404 Not Found'
            $type = 'text/plain'
            $data = [byte[]]@()
            if ($method -in 'GET','HEAD' -and $name -match '^[a-zA-Z0-9_. /-]+$' -and !$name.Contains('..')) {
                $file = [IO.Path]::GetFullPath([IO.Path]::Combine($root, $name))
                if ($file.StartsWith($root + '\', [StringComparison]::OrdinalIgnoreCase) -and [IO.File]::Exists($file)) {
                    $status = '200 OK'
                    $data = [IO.File]::ReadAllBytes($file)
                    $type = $types[[IO.Path]::GetExtension($file)]
                    if (!$type) { $type = 'application/octet-stream' }
                }
            }
            $headers = @("HTTP/1.1 $status", "Content-Type: $type", "Content-Length: $($data.Length)", "Connection: close", "Cache-Control: no-store",'','') -join [Environment]::NewLine
            $bytes = [Text.Encoding]::ASCII.GetBytes($headers)
            $stream.Write($bytes, 0, $bytes.Length)
            if ($method -eq 'GET') { $stream.Write($data, 0, $data.Length) }
        } catch [IO.IOException] {
            continue
        } finally {
            $client.Dispose()
        }
    }
} finally {
    $server.Stop()
}
