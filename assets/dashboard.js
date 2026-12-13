/* Philippine corn dashboard: small interaction layer on top of flexdashboard.
   It only changes how the pages behave (focus, motion, titles, scrolling
   tables); it never touches the data, the charts' values or the tables'
   contents. Everything stays visible if this script does not run. */
(function () {
  "use strict";

  var motionQuery = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)");
  function reduceMotion() { return !!(motionQuery && motionQuery.matches); }
  var baseTitle = document.title;

  function onReady(fn) {
    if (document.readyState !== "loading") fn();
    else document.addEventListener("DOMContentLoaded", fn);
  }
  function debounce(fn, ms) {
    var t;
    return function () { window.clearTimeout(t); t = window.setTimeout(fn, ms); };
  }

  // ---- Page names ---------------------------------------------------------
  // Name the active page for screen readers and in the browser tab.
  function markActive(link) {
    var links = document.querySelectorAll(".navbar-nav.navbar-left > li > a");
    Array.prototype.forEach.call(links, function (a) { a.removeAttribute("aria-current"); });
    if (!link) return;
    link.setAttribute("aria-current", "page");
    var name = (link.textContent || "").trim();
    document.title = name ? name + " · " + baseTitle : baseTitle;
  }
  function pageFor(link) {
    var id = (link.getAttribute("href") || "").replace(/^#/, "");
    return id ? document.getElementById(id) : null;
  }

  // ---- Scroll reveals -----------------------------------------------------
  // Section headings and card titles that start below the fold fade up into
  // place the first time they enter the viewport, once. Headings already on
  // screen at first paint are left alone, and nothing is hidden when the
  // reader prefers reduced motion or the browser lacks IntersectionObserver.
  var REVEAL = ".section-head, .page-intro, .chart-wrapper > .chart-title";
  var observer = null;

  function reveal(el, instant) {
    if (instant) el.classList.add("is-instant");
    el.classList.add("is-revealed");
    if (observer) observer.unobserve(el);
  }
  function setUpReveals() {
    if (reduceMotion() || !("IntersectionObserver" in window)) return;
    observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (entry.isIntersecting) reveal(entry.target, false);
      });
    }, { rootMargin: "0px 0px -6% 0px", threshold: 0.01 });

    var fold = window.innerHeight || document.documentElement.clientHeight;
    Array.prototype.forEach.call(document.querySelectorAll(REVEAL), function (el) {
      if (!el.textContent.trim() || el.closest(".hero")) return;
      var r = el.getBoundingClientRect();
      var onPage = r.width > 0 || r.height > 0;  // its page is the one shown
      if (onPage && r.top < fold) return;        // already on screen: no reveal
      el.classList.add("reveal");
      observer.observe(el);
    });
  }
  // A reader who turns on reduced motion mid-visit sees everything at once.
  if (motionQuery && motionQuery.addEventListener) {
    motionQuery.addEventListener("change", function () {
      if (!reduceMotion()) return;
      Array.prototype.forEach.call(document.querySelectorAll(".reveal"), function (el) { reveal(el, true); });
    });
  }

  // ---- Focus --------------------------------------------------------------
  // Move keyboard focus to the new page's heading after an in-page link
  // (for example "Explore the analysis") switches pages.
  function focusPage(page) {
    if (!page) return null;
    // the first of these that the page has, in this order of preference
    var target = page.querySelector(".page-intro h2") || page.querySelector(".hero h1") ||
      page.querySelector("h2") || page.querySelector(".chart-title:not(:empty)");
    if (!target) return null;
    // focus shows at once, so a heading that is still fading in arrives now
    var fading = target.closest(".reveal");
    if (fading) reveal(fading, true);
    if (!target.hasAttribute("tabindex")) target.setAttribute("tabindex", "-1");
    target.focus({ preventScroll: true });
    return target;
  }

  // ---- Tables that scroll sideways ----------------------------------------
  // A table wider than its card scrolls inside its own box. That box gets a
  // name and a Tab stop (so arrow keys can scroll it) and a short hint above.
  function cardTitle(el) {
    var card = el.closest(".chart-wrapper");
    var title = card && card.querySelector(".chart-title");
    if (!title) return "Table";
    var copy = title.cloneNode(true);
    Array.prototype.forEach.call(copy.querySelectorAll(".topic, .chart-sub"), function (n) { n.remove(); });
    return copy.textContent.replace(/\s+/g, " ").trim() || "Table";
  }
  function markScrollable() {
    var boxes = document.querySelectorAll(".table-card .chart-stage, .dataTables_wrapper .dt-scroll");
    Array.prototype.forEach.call(boxes, function (box) {
      // a DT card scrolls in its inner box, not in the card's stage
      if (box.classList.contains("chart-stage") && box.querySelector(".dt-scroll")) return;
      if (!box.offsetWidth) return;  // on a page that is not shown
      var wide = box.scrollWidth > box.clientWidth + 1;
      var hint = box.previousElementSibling;
      var hasHint = hint && hint.classList.contains("scroll-hint");
      box.classList.add("scroll-x");
      if (wide) {
        box.setAttribute("tabindex", "0");
        box.setAttribute("role", "region");
        box.setAttribute("aria-label", cardTitle(box) + " (scrolls sideways)");
        if (!hasHint) {
          var p = document.createElement("p");
          p.className = "scroll-hint";
          p.innerHTML = '<i class="fa fa-arrows-left-right" aria-hidden="true"></i>Scroll sideways to see every column';
          box.parentNode.insertBefore(p, box);
        }
      } else {
        box.removeAttribute("tabindex");
        box.removeAttribute("role");
        box.removeAttribute("aria-label");
        if (hasHint) hint.remove();
      }
    });
  }

  // ---- Header -------------------------------------------------------------
  // The corn icon and the site title become one link to the homepage, laid
  // out side by side (see "Header" in dashboard.css). The icon is decorative
  // there, because the title names the link.
  function buildBrandLink() {
    var header = document.querySelector(".navbar-header");
    var logo = header && header.querySelector(".navbar-logo");
    var brand = header && header.querySelector(".navbar-brand");
    if (!header || !brand || header.querySelector(".brand-link")) return;
    // the first page is the homepage (flexdashboard may not have built its
    // page links yet, so look at the pages themselves)
    var home = document.querySelector(".section.level1[id]");
    var link = document.createElement("a");
    link.className = "brand-link";
    link.setAttribute("href", home ? "#" + home.id : "#");
    header.insertBefore(link, logo || brand);
    if (logo) {
      link.appendChild(logo);
      logo.classList.remove("pull-left");
      var img = logo.querySelector("img");
      if (img) img.setAttribute("alt", "");
    }
    link.appendChild(brand);
    // runs before flexdashboard's own link handling, so the page changes once
    link.addEventListener("click", function (e) {
      if (e.metaKey || e.ctrlKey || e.shiftKey || e.button > 0) return;
      e.preventDefault();
      e.stopImmediatePropagation();
      var href = link.getAttribute("href");
      if (window.FlexDashboardUtils && href.length > 1) window.FlexDashboardUtils.showPage(href);
      else window.scrollTo({ top: 0, behavior: reduceMotion() ? "auto" : "smooth" });
    }, true);
  }
  // The title may wrap onto more lines on a narrow screen or when zoomed, so
  // the page starts below the header's real height, not a fixed one.
  function syncHeaderHeight() {
    var header = document.querySelector(".navbar-header");
    if (!header || !header.offsetHeight) return;
    document.documentElement.style.setProperty("--nav-live", header.offsetHeight + "px");
  }

  onReady(function () {
    buildBrandLink();
    syncHeaderHeight();
    var headerEl = document.querySelector(".navbar-header");
    if (headerEl && "ResizeObserver" in window) new ResizeObserver(syncHeaderHeight).observe(headerEl);
    else window.addEventListener("resize", debounce(syncHeaderHeight, 100));
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(syncHeaderHeight);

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
      if (!focusPage(active) && active) { active.setAttribute("tabindex", "-1"); active.focus(); }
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
      // a new page starts at its top; an instant jump when motion is reduced
      window.scrollTo({ top: 0, behavior: reduceMotion() ? "auto" : "smooth" });
      // after the link's own jump to "#page", which would otherwise take the
      // focus back to the top of the document
      if (fromContent) window.setTimeout(function () { focusPage(page); }, 30);
      fromContent = false;
      markScrollable();
      if ($.fn.dataTable) $(page).find("table.dataTable").each(function () {
        if ($.fn.dataTable.isDataTable(this)) steady($(this).DataTable().settings()[0]);
      });
    });

    // Initial state (flexdashboard may restore a bookmarked page).
    window.setTimeout(function () {
      markActive(document.querySelector(".navbar-nav.navbar-left > li.active > a"));
      setUpReveals();
      markScrollable();
    }, 0);
    window.addEventListener("resize", debounce(function () {
      $(".dt-scroll").removeData("full-h");
      if ($.fn.dataTable) $.fn.dataTable.tables().forEach(function (t) { steady($(t).DataTable().settings()[0]); });
      markScrollable();
    }, 150));

    // Searchable table: announce the row count, and keep the table the
    // height of a full page while a search or filter shows fewer rows, so
    // the controls and the rows below do not jump. Rows are one line high,
    // so a full page is the header plus page length times one row.
    function steady(settings) {
      var box = $(settings.nTableWrapper).find(".dt-scroll");
      if (!box.length || !$.fn.dataTable) return;
      var api = new $.fn.dataTable.Api(settings);
      var len = api.page.len();
      var shown = api.rows({ page: "current" }).count();
      var full = box.data("full-h") || {};
      var row = $(settings.nTable).find("tbody tr:not(:has(.dataTables_empty))").first();
      if (!box[0].offsetWidth) return;  // on a page that is not shown yet
      if (row.length && row[0].offsetHeight) box.data("row-h", row[0].offsetHeight);
      box.css("min-height", "");
      if (len < 1) return;
      if (shown >= len) {           // a full page: remember its height
        full[len] = box[0].offsetHeight;
        box.data("full-h", full);
        return;
      }
      var h = full[len];
      if (!h && box.data("row-h")) {  // not seen yet: header plus len rows
        var head = $(settings.nTable).find("thead")[0];
        h = (head ? head.offsetHeight : 0) + len * box.data("row-h") + (box[0].offsetHeight - box[0].clientHeight);
      }
      if (h) box.css("min-height", Math.ceil(h) + "px");
    }
    $(document).on("init.dt", function (e, settings) {
      $(settings.nTableWrapper).find(".dataTables_info").attr({ "aria-live": "polite", role: "status" });
      steady(settings);
      markScrollable();
    });
    $(document).on("draw.dt", function (e, settings) { steady(settings); });
    // tables drawn before this script ran
    window.setTimeout(function () {
      if (!$.fn.dataTable) return;
      $.fn.dataTable.tables().forEach(function (t) {
        var s = $(t).DataTable().settings()[0];
        $(s.nTableWrapper).find(".dataTables_info").attr({ "aria-live": "polite", role: "status" });
        steady(s);
      });
    }, 0);
  });
})();
