// Menu mobile et année du pied de page
(function () {
  var bouton = document.querySelector(".menu-bouton");
  var menu = document.getElementById("menu");
  if (bouton && menu) {
    bouton.addEventListener("click", function () {
      var ouvert = menu.classList.toggle("ouvert");
      bouton.setAttribute("aria-expanded", ouvert ? "true" : "false");
    });
    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape" && menu.classList.contains("ouvert")) {
        menu.classList.remove("ouvert");
        bouton.setAttribute("aria-expanded", "false");
        bouton.focus();
      }
    });
  }
  var a = document.querySelector("[data-annee]");
  if (a) a.textContent = new Date().getFullYear();
})();

// Articles déroulants : ouvre l'article visé par l'adresse (articles.html#nom-de-l-article)
(function () {
  function ouvrir() {
    var id = decodeURIComponent(location.hash.slice(1));
    var el = id && document.getElementById(id);
    if (el && el.tagName === "DETAILS") { el.open = true; el.scrollIntoView(); }
  }
  ouvrir();
  window.addEventListener("hashchange", ouvrir);
})();
