// SPDX-License-Identifier: LGPL-3.0-only
// SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>

// The themes site's three conveniences: the colour mode (auto follows the
// system), a theme picker on the index that swaps the stylesheet the site
// wears, and copy buttons on the swatches. Remembered choices are a per-viewer
// convenience, so storage failing changes nothing but the memory.
(function () {
  "use strict";

  var root = document.documentElement;

  function load(key) {
    try { return window.localStorage.getItem(key); } catch (e) { return null; }
  }

  function save(key, value) {
    try { window.localStorage.setItem(key, value); } catch (e) { /* not remembered */ }
  }

  function setMode(mode) {
    if (mode === "light" || mode === "dark") {
      root.setAttribute("data-mode", mode);
    } else {
      root.removeAttribute("data-mode");
      mode = "auto";
    }
    document.querySelectorAll(".mode button").forEach(function (b) {
      b.setAttribute("aria-pressed", String(b.getAttribute("data-mode") === mode));
    });
  }

  setMode(load("themes-mode"));
  document.querySelectorAll(".mode button").forEach(function (b) {
    b.addEventListener("click", function () {
      var mode = b.getAttribute("data-mode");
      setMode(mode);
      save("themes-mode", mode);
    });
  });

  var picker = document.getElementById("theme-picker");
  var sheet = document.getElementById("theme-css");
  if (picker && sheet) {
    var base = document.body.getAttribute("data-root") || "";
    var wear = function (name) {
      sheet.setAttribute("href", base + "assets/themes/" + name + ".css");
    };
    var remembered = load("themes-site-theme");
    if (remembered && picker.querySelector('option[value="' + remembered + '"]')) {
      picker.value = remembered;
      wear(remembered);
    }
    picker.addEventListener("change", function () {
      wear(picker.value);
      save("themes-site-theme", picker.value);
    });
  }

  // The screenshots: a click opens them as a slideshow over the page, so the
  // reader steps through them without leaving it. Without the script each
  // thumbnail is still a plain link to its image.
  var shots = Array.prototype.slice.call(document.querySelectorAll(".shots .shot a"));
  if (shots.length > 0) {
    var box = document.createElement("div");
    box.className = "lightbox";
    box.hidden = true;
    box.setAttribute("role", "dialog");
    box.setAttribute("aria-modal", "true");
    box.setAttribute("aria-label", "Screenshots");
    box.innerHTML =
      '<button type="button" class="lb-close" aria-label="Close">\u00d7</button>' +
      '<button type="button" class="lb-prev" aria-label="Previous screenshot">\u2039</button>' +
      '<figure><img alt=""><figcaption><span class="lb-caption"></span> ' +
      '<span class="lb-count"></span></figcaption></figure>' +
      '<button type="button" class="lb-next" aria-label="Next screenshot">\u203a</button>';
    document.body.appendChild(box);
    var img = box.querySelector("img");
    var caption = box.querySelector(".lb-caption");
    var count = box.querySelector(".lb-count");
    var at = 0;
    var opener = null;

    var show = function (i) {
      at = (i + shots.length) % shots.length;
      var link = shots[at];
      var thumb = link.querySelector("img");
      var fig = link.closest("figure");
      var text = fig ? fig.querySelector("figcaption") : null;
      img.src = link.getAttribute("href");
      img.alt = thumb ? thumb.alt : "";
      caption.textContent = text ? text.textContent : "";
      count.textContent = (at + 1) + " / " + shots.length;
    };
    var open = function (i) {
      opener = shots[i];
      show(i);
      box.hidden = false;
      document.body.classList.add("lb-open");
      box.querySelector(".lb-close").focus();
    };
    var close = function () {
      box.hidden = true;
      document.body.classList.remove("lb-open");
      if (opener && opener.focus) { opener.focus(); }
    };

    shots.forEach(function (link, i) {
      link.addEventListener("click", function (e) {
        e.preventDefault();
        open(i);
      });
    });
    box.querySelector(".lb-close").addEventListener("click", close);
    box.querySelector(".lb-prev").addEventListener("click", function () { show(at - 1); });
    box.querySelector(".lb-next").addEventListener("click", function () { show(at + 1); });
    // A click on the dark backdrop, not on the picture or a button, closes it.
    box.addEventListener("click", function (e) {
      if (e.target === box || e.target.tagName === "FIGURE") { close(); }
    });
    document.addEventListener("keydown", function (e) {
      if (box.hidden) { return; }
      if (e.key === "Escape") { close(); }
      else if (e.key === "ArrowLeft") { show(at - 1); }
      else if (e.key === "ArrowRight") { show(at + 1); }
      else if (e.key === "Tab") {
        // Keep focus inside the slideshow while it is open.
        var buttons = box.querySelectorAll("button");
        var first = buttons[0], last = buttons[buttons.length - 1];
        if (e.shiftKey && document.activeElement === first) { e.preventDefault(); last.focus(); }
        else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
      }
    });
    // A horizontal swipe steps on a touch screen.
    var startX = null;
    box.addEventListener("touchstart", function (e) { startX = e.touches[0].clientX; }, { passive: true });
    box.addEventListener("touchend", function (e) {
      if (startX === null) { return; }
      var dx = e.changedTouches[0].clientX - startX;
      startX = null;
      if (Math.abs(dx) > 40) { show(dx < 0 ? at + 1 : at - 1); }
    });
  }

  document.querySelectorAll("button.copy").forEach(function (b) {
    b.addEventListener("click", function () {
      var value = b.getAttribute("data-copy");
      if (!navigator.clipboard) { return; }
      navigator.clipboard.writeText(value).then(function () {
        b.textContent = "copied";
        setTimeout(function () { b.textContent = "copy"; }, 1200);
      });
    });
  });
})();
