param([switch]$UseExistingBuild)
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    if (!$UseExistingBuild) {
        & flutter build web --release --no-web-resources-cdn
        if ($LASTEXITCODE) { throw 'Flutter web build failed.' }
    }
    foreach ($file in 'index.html','flutter_bootstrap.js','main.dart.js','canvaskit/canvaskit.wasm','assets/FontManifest.json') {
        if (!(Test-Path -LiteralPath "build/web/$file")) { throw "Missing web file $file" }
    }
    $stage = Join-Path $PWD ("build/classroom-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $stage | Out-Null
    git archive --format=zip --prefix=source/ -o "$stage/source.zip" HEAD
    if ($LASTEXITCODE) { throw 'Commit the source before packaging.' }
    Expand-Archive -LiteralPath "$stage/source.zip" -DestinationPath $stage
    Copy-Item -LiteralPath 'tool/Open FoodWise.cmd','tool/serve_demo.ps1','tool/START HERE.txt' -Destination $stage
    Copy-Item -LiteralPath build/web -Destination "$stage/site" -Recurse -Exclude '*.deps','*.map'
    Compress-Archive -LiteralPath "$stage/source","$stage/site","$stage/Open FoodWise.cmd","$stage/serve_demo.ps1","$stage/START HERE.txt" -DestinationPath FoodWise-Classroom.zip -Force
    Write-Host 'Created FoodWise-Classroom.zip'
} finally {
    Pop-Location
}
