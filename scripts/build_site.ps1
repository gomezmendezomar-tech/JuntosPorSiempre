$ErrorActionPreference = 'Stop'

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$imagesRoot = Join-Path $projectRoot 'imagenes'
$siteRoot = Join-Path $projectRoot '_site'
$categories = @('Hogar', 'Aventuras', 'Celebraciones', 'Vacaciones')
$imageExtensions = @('.jpg', '.jpeg', '.png', '.gif', '.webp', '.avif', '.bmp')

if (-not (Test-Path -LiteralPath $imagesRoot -PathType Container)) {
  throw "No se encontró la carpeta de imágenes: $imagesRoot"
}

$yearFolders = @(Get-ChildItem -LiteralPath $imagesRoot -Directory | Where-Object { $_.Name -match '^\d{4}$' } | Sort-Object Name)
if ($yearFolders.Count -eq 0) {
  throw "No se encontraron carpetas de años dentro de $imagesRoot"
}

$manifest = [ordered]@{}
foreach ($yearFolder in $yearFolders) {
  $albums = [ordered]@{}
  foreach ($category in $categories) {
    $albumFolder = Join-Path $yearFolder.FullName $category
    $photos = @()
    if (Test-Path -LiteralPath $albumFolder -PathType Container) {
      $photos = @(Get-ChildItem -LiteralPath $albumFolder -File |
        Where-Object { $imageExtensions -contains $_.Extension.ToLowerInvariant() } |
        Sort-Object Name |
        ForEach-Object { "imagenes/$($yearFolder.Name)/$category/$($_.Name)" })
    }
    $albums[$category] = $photos
  }
  $manifest[$yearFolder.Name] = $albums
}

if (Test-Path -LiteralPath $siteRoot) {
  Remove-Item -LiteralPath $siteRoot -Recurse -Force
}
New-Item -ItemType Directory -Path $siteRoot | Out-Null
Copy-Item -LiteralPath (Join-Path $projectRoot 'index.html') -Destination (Join-Path $siteRoot 'index.html')
Copy-Item -LiteralPath $imagesRoot -Destination $siteRoot -Recurse

$json = ConvertTo-Json -InputObject $manifest -Depth 10
$encoding = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllText((Join-Path $siteRoot 'fotos.json'), $json + [Environment]::NewLine, $encoding)

Write-Output "Sitio generado en $siteRoot"
