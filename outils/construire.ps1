# Construit le site : assemble sources\gabarit.html et chaque page de sources\pages\ dans docs\,
# puis écrit sitemap.xml et robots.txt.
# Lancement : powershell -NoProfile -ExecutionPolicy Bypass -File outils\construire.ps1
#
# Chaque page commence par une ligne de réglages :
# <!--{"fichier":"index.html","titre":"...","description":"...","nav":"accueil","priorite":"1.0"}-->

# Adresse définitive du site. À changer une fois le nom de domaine acheté, puis relancer ce script.
$Base = "https://ndfycad.github.io/cartesyane-conseil"

$ErrorActionPreference = "Stop"
$racine = Split-Path $PSScriptRoot -Parent
$utf8 = New-Object System.Text.UTF8Encoding $false
$gabarit = [IO.File]::ReadAllText((Join-Path $racine "sources\gabarit.html"), $utf8)
$version = Get-Date -Format "yyyyMMddHHmm"
$aujourdhui = Get-Date -Format "yyyy-MM-dd"

# Menu principal : clé de page, lien, libellé
$menu = @(
  @("finance", "finance-entreprise.html", "Finance d'entreprise"),
  @("missions", "missions-specifiques.html", "Missions spécifiques"),
  @("formation", "formation-enseignement.html", "Formation"),
  @("references", "references.html", "Références"),
  @("consultant", "yann-chouillou.html", "Le consultant"),
  @("ensemble", "travailler-ensemble.html", "Travailler ensemble"),
  @("articles", "articles.html", "Articles")
)

# Espaces insécables de la typographie française, hors balises et hors scripts
function Set-Typo([string]$html) {
  $morceaux = [regex]::Split($html, "(<script[\s\S]*?</script>|<[^>]+>)")
  for ($i = 0; $i -lt $morceaux.Length; $i++) {
    $m = $morceaux[$i]
    if ($m.StartsWith("<")) { continue }
    $m = [regex]::Replace($m, " ([;!?])", ([string][char]0x202F + '$1'))
    $m = [regex]::Replace($m, " :", ([string][char]0x00A0 + ":"))
    $m = $m.Replace("« ", "«" + [char]0x00A0).Replace(" »", [string][char]0x00A0 + "»")
    $morceaux[$i] = $m
  }
  return ($morceaux -join "")
}

$plan = @()
Get-ChildItem (Join-Path $racine "sources\pages") -Filter *.html | ForEach-Object {
  $texte = [IO.File]::ReadAllText($_.FullName, $utf8)
  $m = [regex]::Match($texte, "^\s*<!--(\{.*?\})-->")
  if (-not $m.Success) { throw "Ligne de réglages absente : $($_.Name)" }
  $r = $m.Groups[1].Value | ConvertFrom-Json
  $contenu = $texte.Substring($m.Length).Trim()

  $nav = ($menu | ForEach-Object {
    $courant = if ($_[0] -eq $r.nav) { ' aria-current="page"' } else { "" }
    "        <li><a href=""$($_[1])""$courant>$($_[2])</a></li>"
  }) -join "`r`n"
  $courantContact = if ($r.nav -eq "contact") { ' aria-current="page"' } else { "" }
  $nav += "`r`n        <li class=""nav-contact""><a class=""bouton"" href=""contact.html""$courantContact>Contact</a></li>"

  $url = if ($r.fichier -eq "index.html") { "$Base/" } else { "$Base/$($r.fichier)" }
  $page = $gabarit.Replace("{{NAV}}", $nav).Replace("{{CONTENU}}", (Set-Typo $contenu)).Replace("{{URL}}", $url)
  $page = $page.Replace("{{TITRE}}", (Set-Typo $r.titre)).Replace("{{DESCRIPTION}}", (Set-Typo $r.description))
  $page = $page.Replace("{{BASE}}", $Base).Replace("{{VERSION}}", $version)
  if ($r.fichier -eq "404.html") { $page = $page.Replace('<meta name="description"', '<meta name="robots" content="noindex"><meta name="description"') }
  [IO.File]::WriteAllText((Join-Path $racine "docs\$($r.fichier)"), $page, $utf8)

  $t = $r.titre.Length; $d = $r.description.Length
  $alerte = if ($t -gt 60 -or $d -lt 120 -or $d -gt 160) { "  <-- à revoir (titre 60 max, description 120 à 160)" } else { "" }
  Write-Host ("{0,-28} titre {1,3}  description {2,3}{3}" -f $r.fichier, $t, $d, $alerte)
  if ($r.priorite) { $plan += @{ url = $url; p = $r.priorite } }
}

$xml = '<?xml version="1.0" encoding="UTF-8"?>' + "`n" + '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">' + "`n"
foreach ($e in ($plan | Sort-Object { - [double]$_.p })) { $xml += "  <url><loc>$($e.url)</loc><lastmod>$aujourdhui</lastmod><priority>$($e.p)</priority></url>`n" }
$xml += "</urlset>`n"
[IO.File]::WriteAllText((Join-Path $racine "docs\sitemap.xml"), $xml, $utf8)
[IO.File]::WriteAllText((Join-Path $racine "docs\robots.txt"), "User-agent: *`nAllow: /`n`nSitemap: $Base/sitemap.xml`n", $utf8)
Write-Host "Site construit dans docs\ (version $version, $($plan.Count) pages dans le plan du site)"
