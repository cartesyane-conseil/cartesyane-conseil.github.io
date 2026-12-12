# Site de Cartesyane Conseil

Site vitrine en HTML et CSS, publié avec GitHub Pages depuis le dossier `docs/`.

- Textes des pages : `sources/pages/*.html` (la première ligne contient le titre et la description de la page)
- Gabarit commun (en-tête, menu, pied de page) : `sources/gabarit.html`
- Mise en forme : `docs/styles.css`
- Construction : `powershell -NoProfile -ExecutionPolicy Bypass -File outils/construire.ps1` assemble les pages dans `docs/` et met à jour `sitemap.xml` et `robots.txt`
- Aperçu local : `outils/Serveur-Local.ps1`, puis http://localhost:8768/
