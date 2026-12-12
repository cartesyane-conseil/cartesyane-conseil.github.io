# Petit serveur web local pour voir le site : http://localhost:8768/
param([int]$Port = 8768, [string]$Racine = (Join-Path $PSScriptRoot "..\docs"))
$Racine = (Resolve-Path $Racine).Path
$types = @{ ".html" = "text/html; charset=utf-8"; ".js" = "text/javascript; charset=utf-8"; ".css" = "text/css; charset=utf-8"; ".xml" = "application/xml"; ".txt" = "text/plain; charset=utf-8"; ".png" = "image/png"; ".jpg" = "image/jpeg"; ".svg" = "image/svg+xml" }
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
Write-Host "Serveur local : http://localhost:$Port/  (racine $Racine)"
while ($l.IsListening) {
  $ctx = $l.GetContext()
  $chemin = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart("/"))
  if (-not $chemin -or $chemin.EndsWith("/")) { $chemin += "index.html" }
  $f = Join-Path $Racine $chemin
  if (-not (Test-Path $f -PathType Leaf)) { $f = Join-Path $Racine "404.html"; $ctx.Response.StatusCode = 404 }
  if ((Resolve-Path $f).Path.StartsWith($Racine)) {
    $b = [IO.File]::ReadAllBytes($f)
    $ext = [IO.Path]::GetExtension($f).ToLower()
    $ctx.Response.ContentType = $(if ($types.ContainsKey($ext)) { $types[$ext] } else { "application/octet-stream" })
    $ctx.Response.Headers.Add("Cache-Control", "no-store")
    $ctx.Response.OutputStream.Write($b, 0, $b.Length)
  }
  $ctx.Response.Close()
}