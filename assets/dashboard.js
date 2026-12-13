/* Philippine corn dashboard: small interaction layer on top of flexdashboard.
   It only changes how the pages behave (focus, motion, titles); it never
   touches the data, the charts' values or the tables' contents. */
(function () {
  "use strict";

  var reduceMotion = window.matchMedia &&
    window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var baseTitle = document.title;

  function onReady(fn) {
    if (document.readyState !== "loading") fn();
    else document.addEventListener("DOMContentLoaded", fn);
  }

  // Name the active page for screen readers and in the browser tab.
  function markActive(link) {
    var links = document.querySelectorAll(".navbar-nav.navbar-left > li > a");
    Array.prototype.forEach.call(links, function (a) { a.removeAttribute("aria-current"); });
    if (!link) return;
    link.setAttribute("aria-current", "page");
    var name = (link.textContent || "").trim();
    document.title = name ? name + " · " + baseTitle : baseTitle;
  }

  // A short fade-and-rise on the new page, so it is clear what changed.
  function animatePage(page) {
    if (!page || reduceMotion) return;
    page.classList.remove("is-entering");
    void page.offsetWidth; // restart the animation
    page.classList.add("is-entering");
    window.setTimeout(function () { page.classList.remove("is-entering"); }, 600);
  }

  function pageFor(link) {
    var id = (link.getAttribute("href") || "").replace(/^#/, "");
    return id ? document.getElementById(id) : null;
  }

  // Move keyboard focus to the new page's heading after an in-page link
  // (for example "Explore the analysis") switches pages.
  function focusPage(page) {
    if (!page) return;
    // the first of these that the page has, in this order of preference
    var target = page.querySelector(".page-intro h2") || page.querySelector(".hero h1") ||
      page.querySelector("h2") || page.querySelector(".chart-title:not(:empty)");
    if (!target) return;
    if (!target.hasAttribute("tabindex")) target.setAttribute("tabindex", "-1");
    target.focus({ preventScroll: true });
  }

  onReady(function () {
    var $ = window.jQuery;
    if (!$) return;

    // Icon-only labels on narrow navbars still need an accessible name.
    $(".navbar-nav.navbar-right > li > a").each(function () {
      var label = $.trim($(this).text());
      if (!label) return;
      $(this).attr("aria-label", label).attr("title", label);
      $(this).contents().filter(function () {
        return this.nodeType === 3 && $.trim(this.nodeValue);
      }).wrap('<span class="nav-label"></span>');
    });

    // Skip link: make it the first thing in the page (and the first Tab stop),
    // then focus the content without changing the URL hash (a hash that is
    // not a page would make flexdashboard jump back to the first page).
    var skip = document.querySelector(".skip-link");
    if (skip) document.body.insertBefore(skip, document.body.firstChild);
    $(".skip-link").on("click", function (e) {
      e.preventDefault();
      var active = document.querySelector(".dashboard-page-wrapper.active") ||
        document.getElementById("dashboard-container");
      focusPage(active);
      var target = active && active.querySelector("h1[tabindex='-1'], h2[tabindex='-1']");
      if (!target && active) { active.setAttribute("tabindex", "-1"); active.focus(); }
    });

    // Page changes from the navbar or from links inside the pages.
    // (capture phase, so this runs before flexdashboard switches the page)
    var fromContent = false;
    document.addEventListener("click", function (e) {
      var a = e.target.closest && e.target.closest("a[href^='#']");
      if (a && a.getAttribute("data-toggle") !== "tab") fromContent = true;
    }, true);
    $(document).on("shown.bs.tab", ".navbar-nav a[data-toggle='tab']", function () {
      var page = pageFor(this);
      markActive(this);
      window.scrollTo({ top: 0, behavior: reduceMotion ? "auto" : "smooth" });
      animatePage(page);
      // after the link's own jump to "#page", which would otherwise take the
      // focus back to the top of the document
      if (fromContent) window.setTimeout(function () { focusPage(page); }, 30);
      fromContent = false;
    });

    // Initial state (flexdashboard may restore a bookmarked page).
    window.setTimeout(function () {
      markActive(document.querySelector(".navbar-nav.navbar-left > li.active > a"));
    }, 0);

    // Searchable table: announce the row count and briefly mark the rows
    // that a search, filter, sort or page change brought into view.
    $(document).on("init.dt", function (e, settings) {
      var wrapper = $(settings.nTableWrapper);
      wrapper.find(".dataTables_info").attr({ "aria-live": "polite", role: "status" });
      var table = $(settings.nTable);
      table.data("dt-ready", true);
    });
    $(document).on("draw.dt", function (e, settings) {
      var table = $(settings.nTable);
      if (!table.data("dt-ready") || reduceMotion) return;
      table.find("tbody tr").removeClass("dt-flash");
      void table[0].offsetWidth;
      table.find("tbody tr").addClass("dt-flash");
    });
  });
})();
