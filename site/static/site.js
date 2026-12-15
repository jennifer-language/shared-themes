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
