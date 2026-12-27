// The soil lookup page (soil-lookup.md). It reads assets/data/soil-lookup.json,
// which 3-proj/3-lookup.R makes. The address bar keeps the county and soil
// (#county=Adams&soil=AaA), so a result can be bookmarked or shared.
(function () {
  "use strict";

  var root = document.getElementById("soil-lookup");
  if (!root) return;
  var ALL = "All of ODT's soils";
  var data, list = [];

  // Make an element: el("p", {class: "x"}, "text", child, ...)
  function el(tag, attrs) {
    var svg = ["svg", "g", "path", "line", "circle", "text", "rect"].indexOf(tag) >= 0;
    var node = svg ? document.createElementNS("http://www.w3.org/2000/svg", tag)
                   : document.createElement(tag);
    Object.keys(attrs || {}).forEach(function (k) { node.setAttribute(k, attrs[k]); });
    for (var i = 2; i < arguments.length; i++) node.append(arguments[i]);
    return node;
  }
  function dollars(x) {
    return x == null ? "\u2013" : "$" + x.toLocaleString("en-US");
  }

  function range(low, high) {
    return low === high ? "the same in every case" : dollars(low) + " to " + dollars(high);
  }

  // ---- the form ----

  root.querySelector(".sl-status").textContent = "Loading the soils\u2026";
  fetch("assets/data/soil-lookup.json")
    .then(function (r) {
      if (!r.ok) throw new Error(r.status);
      return r.json();
    })
    .then(function (json) { data = json; start(); })
    .catch(function () {
      root.querySelector(".sl-status").textContent =
        "The soils couldn't be loaded. Please reload the page.";
    });

  var county, search, soil, count, result;

  function start() {
    county = el("select", {id: "sl-county"},
                el("option", {value: ""}, "Choose a county"));
    Object.keys(data.counties).forEach(function (name) {
      county.append(el("option", {}, name));
    });
    county.append(el("option", {}, ALL));
    search = el("input", {id: "sl-search", type: "search", autocomplete: "off",
                          placeholder: "Map symbol or name, such as Blount"});
    soil = el("select", {size: 8, "aria-label": "Matching soils"});
    count = el("p", {class: "sl-hint", role: "status"});
    result = el("div", {"aria-live": "polite"});
    root.replaceChildren(
      el("div", {class: "sl-field"},
         el("label", {for: "sl-county"}, "County"), county),
      el("div", {class: "sl-field", hidden: ""},
         el("label", {for: "sl-search"}, "Soil"), search, soil, count),
      result);

    county.addEventListener("change", function () {
      search.value = "";
      pickCounty();
      result.replaceChildren();
      save();
    });
    search.addEventListener("input", filter);
    soil.addEventListener("change", function () { show(list[+soil.value]); save(); });
    window.addEventListener("hashchange", restore);
    restore();
  }

  // Each entry: symbol, name, position in data.soils, match, farmable, acres
  function pickCounty() {
    var name = county.value;
    soil.closest(".sl-field").hidden = !name;
    list = name === ALL
      ? data.soils.map(function (s, i) { return ["", s[0], i]; })
      : data.counties[name] || [];
    filter();
  }

  function filter() {
    var words = search.value.toLowerCase().split(/\s+/).filter(Boolean);
    var options = [];
    list.forEach(function (row, i) {
      var text = row[0] ? row[0] + " \u2013 " + row[1] : row[1];
      var plain = text.toLowerCase();
      if (words.every(function (w) { return plain.indexOf(w) >= 0; })) {
        options.push(el("option", {value: i}, text));
      }
    });
    soil.replaceChildren.apply(soil, options);
    count.textContent = options.length === 0
      ? "No soil matches. Try part of the name."
      : options.length.toLocaleString("en-US") +
        (options.length === 1 ? " soil" : " soils");
  }

  // ---- the address bar ----

  function save() {
    var row = list[+soil.value];
    var p = new URLSearchParams();
    if (county.value) p.set("county", county.value);
    if (soil.value && row) p.set("soil", row[0] || row[1]);
    history.replaceState(null, "", "#" + p);
  }

  function restore() {
    var p = new URLSearchParams(location.hash.slice(1));
    if (!p.get("county")) return;
    county.value = p.get("county");
    if (county.selectedIndex < 0) { county.value = ""; return; }
    search.value = "";
    pickCounty();
    result.replaceChildren();
    var i = list.findIndex(function (r) { return (r[0] || r[1]) === p.get("soil"); });
    if (i < 0) return;
    soil.value = i;
    show(list[i]);
  }

  // ---- the result ----

  function show(row) {
    var s = data.soils[row[2]];
    var last = data.years.length - 1;
    var parts = [el("h2", {}, row[0] ? row[0] + ": " + row[1] : row[1])];

    var about = [];
    if (row[0]) {
      about.push("ODT's name: " + s[0]);
      about.push(row[5].toLocaleString("en-US") + " acres in " + county.value + " County");
    }
    if (s[1] != null) about.push("productivity index " + s[1]);
    if (about.length) parts.push(el("p", {}, about.join("; ") + "."));

    if (row[0] && row[3] !== "exact") {
      parts.push(el("p", {class: "sl-note"},
        "ODT's table doesn't list this exact soil, so this is the closest one. " +
        "Your county auditor may have picked another."));
    }
    if (row[0] && row[4] !== "cropland") {
      parts.push(el("p", {class: "sl-note"},
        "This land isn't well suited to crops (we list it as \u201c" + row[4] +
        "\u201d). The cropland value only applies where it's farmed."));
    }

    var tiles = el("div", {class: "sl-tiles"},
      el("div", {}, "Cropland, " + data.years[last], el("b", {}, dollars(s[2][last])), "an acre"),
      el("div", {}, "Woodland, " + data.years[last], el("b", {}, dollars(s[3][last])), "an acre"));
    if (s[4][1] != null) {
      tiles.append(el("div", {}, "Cropland, " + data.projected_years[0] + " (projected)",
        el("b", {}, dollars(s[4][1])),
        range(s[4][0], s[4][2])));
    }
    parts.push(tiles, chart(s), table(s));
    result.replaceChildren.apply(result, parts);
  }

  // One entry per year: the published value, or low, expected and high
  function series(s) {
    return data.years.map(function (y, i) { return {year: y, value: s[2][i], wood: s[3][i]}; })
      .concat(data.projected_years.map(function (y, i) {
        return {year: y, projected: true, low: s[4][3 * i], value: s[4][3 * i + 1],
                high: s[4][3 * i + 2]};
      }));
  }

  function table(s) {
    var body = el("tbody", {});
    series(s).reverse().forEach(function (d) {
      body.append(el("tr", {},
        el("td", {}, d.projected ? d.year + " (projected)" : String(d.year)),
        el("td", {}, dollars(d.value)),
        el("td", {}, d.projected && d.low != null ? range(d.low, d.high) : ""),
        el("td", {}, d.projected ? "" : dollars(d.wood))));
    });
    return el("div", {class: "sl-table"}, el("table", {},
      el("thead", {}, el("tr", {}, el("th", {}, "Tax year"), el("th", {}, "Cropland"),
        el("th", {}, "Low to high"), el("th", {}, "Woodland"))), body));
  }

  function chart(s) {
    // As wide as the page, so the text keeps its size on a phone
    var W = Math.min(500, root.clientWidth || 500), H = 240, left = 48, right = 12, top = 24, bottom = 24;
    var all = series(s), points = all.filter(function (d) { return d.value != null; });
    var max = Math.max.apply(null, points.map(function (d) { return d.high || d.value; }));
    var step = [100, 200, 500, 1000, 2000].find(function (k) { return max / k <= 5; }) || 5000;
    max = Math.ceil(max / step) * step;
    var first = all[0].year, span = all[all.length - 1].year - first;
    function x(year) { return left + (year - first) / span * (W - left - right); }
    function y(v) { return H - bottom - v / max * (H - top - bottom); }
    function path(ds) {
      return "M" + ds.map(function (d) { return x(d.year) + "," + y(d.value); }).join("L");
    }

    var svg = el("svg", {viewBox: "0 0 " + W + " " + H, role: "img",
      "aria-label": "Line chart of the cropland value by tax year. The table below has the same numbers."});
    for (var v = 0; v <= max; v += step) {
      svg.append(el("line", {x1: left, x2: W - right, y1: y(v), y2: y(v), stroke: "#e4e4e0"}),
                 el("text", {x: left - 6, y: y(v) + 4, "text-anchor": "end"}, dollars(v)));
    }
    all.forEach(function (d) {
      if ((d.year - first) % 3 === 0) {
        svg.append(el("text", {x: x(d.year), y: H - 6, "text-anchor": "middle"}, String(d.year)));
      }
    });
    svg.append(el("text", {x: left, y: 12}, "Cropland value, dollars per acre"));

    var past = points.filter(function (d) { return !d.projected; });
    var ahead = points.filter(function (d) { return d.projected; });
    if (ahead.length) {
      var from = past.slice(-1);
      var upper = from.concat(ahead).map(function (d) { return x(d.year) + "," + y(d.high || d.value); });
      var lower = from.concat(ahead).map(function (d) { return x(d.year) + "," + y(d.low || d.value); });
      svg.append(
        el("path", {d: "M" + upper.concat(lower.reverse()).join("L") + "Z", fill: "#2a78d6", opacity: 0.15}),
        el("path", {d: path(from.concat(ahead)), fill: "none", stroke: "#2a78d6",
                    "stroke-width": 2, "stroke-dasharray": "5 4"}),
        el("text", {x: W - right, y: 12, "text-anchor": "end"}, "Projected"));
    }
    if (past.length) {
      svg.append(el("path", {d: path(past), fill: "none", stroke: "#2a78d6",
                             "stroke-width": 2, "stroke-linejoin": "round"}));
    }

    // Show the year nearest to the pointer
    var line = el("line", {y1: top, y2: H - bottom, stroke: "#999", visibility: "hidden"});
    var dot = el("circle", {r: 4.5, fill: "#2a78d6", stroke: "#fff", "stroke-width": 2, visibility: "hidden"});
    svg.append(line, dot);
    var tip = el("div", {class: "sl-tip", hidden: ""});
    var box = el("div", {class: "sl-chart"}, svg, tip);
    svg.addEventListener("pointermove", function (e) {
      var r = svg.getBoundingClientRect(), at = (e.clientX - r.left) / r.width * W;
      var d = points.reduce(function (a, b) {
        return Math.abs(x(b.year) - at) < Math.abs(x(a.year) - at) ? b : a;
      });
      line.setAttribute("x1", x(d.year)); line.setAttribute("x2", x(d.year));
      dot.setAttribute("cx", x(d.year)); dot.setAttribute("cy", y(d.value));
      [line, dot].forEach(function (n) { n.setAttribute("visibility", "visible"); });
      tip.replaceChildren(el("b", {}, d.year + (d.projected ? " (projected)" : "")),
        el("br", {}), dollars(d.value));
      if (d.projected) tip.append(el("br", {}), range(d.low, d.high));
      tip.hidden = false;
      var px = x(d.year) / W * r.width;
      tip.style.left = (px > r.width / 2 ? px - tip.offsetWidth - 10 : px + 10) + "px";
    });
    svg.addEventListener("pointerleave", function () {
      tip.hidden = true;
      [line, dot].forEach(function (n) { n.setAttribute("visibility", "hidden"); });
    });
    return box;
  }
})();
