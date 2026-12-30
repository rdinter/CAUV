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
    return low === high ? dollars(low) : dollars(low) + " to " + dollars(high);
  }

  // The two ranges of a projection, on a line each
  function ranges(d) {
    return d.low === d.high ? ["The same in every simulation"]
      : ["Even odds: " + range(d.midLow, d.midHigh), el("br", {}),
         "95% range: " + range(d.low, d.high)];
  }

  // One year's projection from the data file, which has five numbers for each
  function projection(s, i) {
    var p = s[4].slice(5 * i, 5 * i + 5);
    return {year: data.projected_years[i], projected: true, low: p[0], midLow: p[1],
            value: p[2], midHigh: p[3], high: p[4]};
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

  var county, search, soil, count, when, result;

  function start() {
    county = el("select", {id: "sl-county"},
                el("option", {value: ""}, "Choose a county"),
                el("option", {}, ALL));
    Object.keys(data.counties).forEach(function (name) {
      county.append(el("option", {}, name));
    });
    search = el("input", {id: "sl-search", type: "search", autocomplete: "off",
                          placeholder: "Map symbol or name, such as Blount"});
    soil = el("select", {size: 8, "aria-label": "Matching soils"});
    count = el("p", {class: "sl-hint", role: "status"});
    when = el("p", {class: "sl-note", hidden: ""});
    result = el("div", {"aria-live": "polite"});
    root.replaceChildren(
      el("div", {class: "sl-field"},
         el("label", {for: "sl-county"}, "County"), county),
      when,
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
    explainSchedule();
    filter();
  }

  // ---- when the county's values change ----

  // The county's last and next years with new values, as of ODT's newest table
  function schedule() {
    var years = data.schedule[county.value];
    if (!years) return null;
    var now = data.years[data.years.length - 1];
    return {
      now: now, all: years,
      last: years.filter(function (r) { return r[0] <= now; }).pop(),
      next: years.find(function (r) { return r[0] > now; })
    };
  }

  function explainSchedule() {
    var plan = schedule();
    when.hidden = !county.value;
    if (!county.value) return;
    if (!plan) {
      when.textContent = "ODT makes a new table every year, but a county only takes up " +
        "new values when its property is reappraised or updated, usually every three years. " +
        "Pick a county to see the values it uses.";
      return;
    }
    when.replaceChildren(
      el("b", {}, county.value + " County's CAUV doesn't change every year. "),
      "It gets new values only when its property is reappraised or updated. The last time " +
      "was tax year " + plan.last[0] + " (" + plan.last[1] + "), and the next is ",
      el("b", {}, "tax year " + plan.next[0]), " (" + plan.next[1] + ").");
  }

  // What the county uses each year: the table from its last reappraisal or
  // update. Starts with the first one on ODT's schedule (2012 to 2014).
  function inUse(s) {
    var yearly = series(s), plan = schedule();
    return yearly.map(function (d) {
      var from = plan.all.filter(function (r) { return r[0] <= d.year; }).pop();
      if (!from) return null;
      var t = yearly.find(function (e) { return e.year === from[0]; });
      return {year: d.year, table: t.year, isNew: t.year === d.year, type: from[1],
              value: t.value, low: t.low, midLow: t.midLow, midHigh: t.midHigh, high: t.high,
              wood: t.wood, projected: t.projected};
    }).filter(Boolean);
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

    var tiles, plan = schedule();
    if (plan) {
      var used = inUse(s);
      var now = used.find(function (d) { return d.year === plan.now; });
      var next = used.find(function (d) { return d.year === plan.next[0]; });
      tiles = el("div", {class: "sl-tiles"},
        el("div", {}, "Cropland, tax year " + plan.now, el("b", {}, dollars(now.value)),
          "from ODT's " + now.table + " table"),
        el("div", {}, "Woodland, tax year " + plan.now, el("b", {}, dollars(now.wood)),
          "from ODT's " + now.table + " table"),
        next && next.value != null
          ? el.apply(null, ["div", {}, "Cropland from " + next.year + " (projected)",
              el("b", {}, dollars(next.value))].concat(ranges(next)))
          : el("div", {}, "Next change", el("b", {}, String(plan.next[0])),
              next ? "no projection for this soil" : "later than our projections go"));
      parts.push(tiles, chart(s, used), usedTable(used),
        el("details", {}, el("summary", {}, "ODT's table for every year"),
          el("p", {}, county.value + " County only uses the tables from its reappraisal and " +
            "update years. The others are for counties on a different schedule."),
          table(s)));
    } else {
      tiles = el("div", {class: "sl-tiles"},
        el("div", {}, "Cropland, " + data.years[last] + " table", el("b", {}, dollars(s[2][last])), "an acre"),
        el("div", {}, "Woodland, " + data.years[last] + " table", el("b", {}, dollars(s[3][last])), "an acre"));
      var soon = projection(s, 0);
      if (soon.value != null) {
        tiles.append(el.apply(null, ["div", {}, "Cropland, " + soon.year + " table (projected)",
          el("b", {}, dollars(soon.value))].concat(ranges(soon))));
      }
      parts.push(tiles, chart(s), table(s));
    }
    result.replaceChildren.apply(result, parts);
  }

  // One entry per year: the published value, or a projection
  function series(s) {
    return data.years.map(function (y, i) { return {year: y, value: s[2][i], wood: s[3][i]}; })
      .concat(data.projected_years.map(function (y, i) { return projection(s, i); }));
  }

  // A table from its column names and rows
  function grid(names, rows) {
    var head = el("tr", {}), body = el("tbody", {});
    names.forEach(function (name) { head.append(el("th", {}, name)); });
    rows.forEach(function (cells) {
      var tr = el("tr", {});
      cells.forEach(function (cell) { tr.append(el("td", {}, String(cell))); });
      body.append(tr);
    });
    return el("div", {class: "sl-table"}, el("table", {class: "table table-sm"}, el("thead", {}, head), body));
  }

  // Our projections, then ODT's values, newest first
  function table(s) {
    var yearly = series(s).reverse(), out = el("div", {});
    var ahead = yearly.filter(function (d) { return d.projected && d.value != null; });
    if (ahead.length) {
      out.append(grid(["Projected", "Cropland", "50% range", "95% range"],
        ahead.map(function (d) {
          return [d.year, dollars(d.value), range(d.midLow, d.midHigh), range(d.low, d.high)];
        })));
    }
    out.append(grid(["Tax year", "Cropland", "Woodland"],
      yearly.filter(function (d) { return !d.projected; }).map(function (d) {
        return [d.year, dollars(d.value), dollars(d.wood)];
      })));
    return out;
  }

  // The values the county uses, newest first, with the years they changed marked
  function usedTable(used) {
    var body = el("tbody", {});
    used.slice().reverse().forEach(function (d) {
      var value = dollars(d.value);
      body.append(el("tr", d.isNew ? {class: "sl-new"} : {},
        el("td", {}, String(d.year)),
        el("td", {}, d.isNew ? "New values (" + d.type + ")" : "No change"),
        el("td", {}, value + (d.projected && d.value != null ? "*" : "")),
        el("td", {}, dollars(d.wood))));
    });
    var out = el("div", {class: "sl-table"}, el("table", {class: "table table-sm"},
      el("thead", {}, el("tr", {}, el("th", {}, "Tax year"), el("th", {}, county.value + " County"),
        el("th", {}, "Cropland"), el("th", {}, "Woodland"))), body));
    var p = used.find(function (d) { return d.projected && d.value != null; });
    if (p) {
      out.append(el("p", {class: "sl-hint"}, "* Projected. " +
        (p.low === p.high ? "It's the same in every simulation"
          : "Even odds it lands between " + dollars(p.midLow) + " and " + dollars(p.midHigh) +
            ". A big swing in prices could push it as far as " + dollars(p.low) + " or " +
            dollars(p.high)) +
        ". We don't project the woodland value."));
    }
    return out;
  }

  // Without `used`, one line for ODT's yearly tables. With it, steps for what
  // the county uses, and the yearly tables as a thin gray line behind them.
  function chart(s, used) {
    // As wide as the page, so the text keeps its size on a phone
    var W = Math.min(800, root.clientWidth || 800), H = 240;
    var left = 48, right = 12, top = 24, bottom = 24, BLUE = "var(--sl-blue)", GRAY = "var(--sl-gray)";
    // The colors are in soil-lookup.css, for light and dark. The 95% range, and
    // the 50% range on top of it:
    var WIDE = "var(--sl-wide)", MIDDLE = "var(--sl-middle)";
    var yearly = series(s), points = yearly.filter(function (d) { return d.value != null; });
    var steps = (used || []).filter(function (d) { return d.value != null; });
    var max = Math.max.apply(null, points.map(function (d) { return d.high || d.value; }));
    var tick = [100, 200, 500, 1000, 2000].find(function (k) { return max / k <= 5; }) || 5000;
    max = Math.ceil(max / tick) * tick;
    // A step runs from its year to the next, so leave room for the last one
    var pad = used ? 1 : 0;
    var first = yearly[0].year, last = yearly[yearly.length - 1].year;
    function x(year) {
      return left + (year - first) / (last - first + pad) * (W - left - right);
    }
    function y(v) { return H - bottom - v / max * (H - top - bottom); }
    function path(ds) {
      return "M" + ds.map(function (d) { return x(d.year) + "," + y(d.value); }).join("L");
    }
    function stepPath(ds) {
      return "M" + ds.map(function (d) {
        return x(d.year) + "," + y(d.value) + "L" + x(d.year + 1) + "," + y(d.value);
      }).join("L");
    }
    function line(d, color, width, dashed) {
      var node = el("path", {d: d, fill: "none", stroke: color, "stroke-width": width,
                             "stroke-linejoin": "round"});
      if (dashed) node.setAttribute("stroke-dasharray", "5 4");
      svg.append(node);
    }

    var svg = el("svg", {viewBox: "0 0 " + W + " " + H, role: "img",
      "aria-label": "Chart of the cropland value by tax year. The table below has the same numbers."});
    for (var v = 0; v <= max; v += tick) {
      svg.append(el("line", {x1: left, x2: W - right, y1: y(v), y2: y(v), stroke: "var(--sl-grid)"}),
                 el("text", {x: left - 6, y: y(v) + 4, "text-anchor": "end"}, dollars(v)));
    }
    yearly.forEach(function (d) {
      if ((d.year - first) % 3 === 0) {
        svg.append(el("text", {x: x(d.year), y: H - 6, "text-anchor": "middle"}, String(d.year)));
      }
    });
    svg.append(el("text", {x: left, y: 12}, "Cropland value, dollars per acre"));

    var past = points.filter(function (d) { return !d.projected; });
    var ahead = past.slice(-1).concat(points.filter(function (d) { return d.projected; }));
    if (used) {
      if (past.length) line(path(past), GRAY, 1);
      if (ahead.length > 1) line(path(ahead), GRAY, 1, true);
      var known = steps.filter(function (d) { return !d.projected; });
      var guess = steps.filter(function (d) { return d.projected; });
      if (guess.length) {
        var a = x(guess[0].year), b = x(guess[guess.length - 1].year + 1);
        [["low", "high", WIDE], ["midLow", "midHigh", MIDDLE]].forEach(function (r) {
          var topEdge = y(guess[0][r[1]]);
          svg.append(el("rect", {x: a, width: b - a, y: topEdge,
            height: y(guess[0][r[0]]) - topEdge, fill: r[2]}));
        });
        // Start from the value it replaces, so the step has a side
        var from = known.length
          ? "M" + a + "," + y(known[known.length - 1].value) + "L" + stepPath(guess).slice(1)
          : stepPath(guess);
        line(from, BLUE, 2.5, true);
      }
      if (known.length) line(stepPath(known), BLUE, 2.5);
    } else {
      if (ahead.length > 1) {
        [["low", "high", WIDE], ["midLow", "midHigh", MIDDLE]].forEach(function (r) {
          // The published value the band starts from has no range
          function edge(end) {
            return ahead.map(function (d) {
              return x(d.year) + "," + y(d.projected ? d[end] : d.value);
            });
          }
          svg.append(el("path", {d: "M" + edge(r[1]).concat(edge(r[0]).reverse()).join("L") + "Z",
                                 fill: r[2]}));
        });
        line(path(ahead), BLUE, 2, true);
      }
      if (past.length) line(path(past), BLUE, 2);
    }

    // One year is always picked, and its values are below the chart. Tap, click,
    // drag sideways, or use the buttons or arrow keys to pick another. A mouse
    // also shows the values of the year it's over, without picking it.
    var rule = el("line", {y1: top, y2: H - bottom, stroke: "var(--sl-gray)"});
    var dot = el("circle", {r: 4.5, fill: BLUE, stroke: "var(--sl-back)", "stroke-width": 2});
    var tip = el("div", {class: "sl-tip", hidden: ""});
    var box = el("div", {class: "sl-chart", tabindex: "-1"}, svg, tip);
    var targets = steps.length ? steps : points;

    // The middle of a year's step, or its point on the line
    function middle(d) { return x(d.year + (steps.length ? 0.5 : 0)); }
    function mark(d) {
      rule.setAttribute("x1", middle(d)); rule.setAttribute("x2", middle(d));
      dot.setAttribute("cx", middle(d)); dot.setAttribute("cy", y(d.value));
    }
    // What to say about a year, after the year and its value
    function details(d) {
      var out = d.projected
        ? ranges(d).filter(function (r) { return typeof r === "string"; }) : [];
      if (steps.length) {
        var odt = yearly.find(function (e) { return e.year === d.year; });
        out.push(d.isNew ? "New values" : "No change since " + d.table);
        if (!d.isNew && odt.value != null) {
          out.push("ODT's " + d.year + " table: " + dollars(odt.value) +
            (odt.projected && !d.projected ? " (projected)" : ""));
        }
      }
      return out;
    }
    function title(d) { return d.year + (d.projected ? " (projected)" : ""); }

    if (targets.length) {
      svg.append(rule, dot);
      var picked;
      var back = el("button", {type: "button", "aria-label": "Previous year"}, "\u2039");
      var forward = el("button", {type: "button", "aria-label": "Next year"}, "\u203a");
      var values = el("div", {class: "sl-values"});
      box.append(el("div", {class: "sl-picked"}, back, values, forward));

      var pick = function (i) {
        if (i === picked || i < 0 || i >= targets.length) return;
        picked = i;
        var d = targets[i];
        mark(d);
        values.replaceChildren(el("b", {}, title(d) + ": " + dollars(d.value)));
        details(d).forEach(function (text) { values.append(el("div", {}, text)); });
        // Not `disabled`, which would drop the keyboard's place at either end
        back.setAttribute("aria-disabled", i === 0);
        forward.setAttribute("aria-disabled", i === targets.length - 1);
      };
      // The target under the pointer
      var under = function (e) {
        var r = svg.getBoundingClientRect(), at = (e.clientX - r.left) / r.width * W;
        return targets.reduce(function (best, d, i) {
          return Math.abs(middle(d) - at) < Math.abs(middle(targets[best]) - at) ? i : best;
        }, 0);
      };
      back.addEventListener("click", function () { pick(picked - 1); });
      forward.addEventListener("click", function () { pick(picked + 1); });
      box.addEventListener("keydown", function (e) {
        var step = {ArrowLeft: -1, ArrowRight: 1}[e.key];
        if (!step || e.altKey || e.ctrlKey || e.metaKey) return;
        e.preventDefault();
        pick(picked + step);
      });
      svg.addEventListener("click", function (e) {
        pick(under(e));
        box.focus({preventScroll: true}); // so the arrow keys work next
      });
      var down = null; // where a finger landed
      svg.addEventListener("pointerdown", function (e) { down = e; });
      svg.addEventListener("pointermove", function (e) {
        // A finger or pen covers the chart, so it picks the year instead. The
        // browser keeps up-and-down drags for scrolling (touch-action in the .css).
        // Wait until it's clearly sideways, so a scroll doesn't change the year.
        if (e.pointerType !== "mouse") {
          var across = down ? Math.abs(e.clientX - down.clientX) : 0;
          if (across > 8 && across > Math.abs(e.clientY - down.clientY)) pick(under(e));
          return;
        }
        var d = targets[under(e)];
        mark(d);
        tip.replaceChildren(el("b", {}, title(d)), el("br", {}), dollars(d.value));
        details(d).forEach(function (text) { tip.append(el("br", {}), text); });
        tip.hidden = false;
        var width = svg.getBoundingClientRect().width, px = middle(d) / W * width;
        tip.style.left = (px > width / 2 ? px - tip.offsetWidth - 10 : px + 10) + "px";
      });
      svg.addEventListener("pointerleave", function () {
        tip.hidden = true;
        mark(targets[picked]);
      });

      // Start at ODT's newest table
      var newest = 0;
      targets.forEach(function (d, i) { if (d.year <= data.years[data.years.length - 1]) newest = i; });
      pick(newest);
    }
    var key = el("p", {class: "sl-key"});
    if (used) {
      key.append(el("i", {class: "sl-blue"}), "Used in " + county.value + " County ",
                 el("i", {class: "sl-gray"}), "ODT's table each year ");
    }
    if (points.length > past.length) {
      key.append(el("i", {class: "sl-dash"}), "Projected ",
                 el("i", {class: "sl-middle"}), "50% range ",
                 el("i", {class: "sl-wide"}), "95% range");
    }
    box.append(key);
    if (points.length > past.length) {
      box.append(el("p", {class: "sl-hint"}, "Projections are our estimates. The value has even " +
        "odds of landing in the 50% range. The 95% range also covers big swings in prices " +
        "and costs. The line can sit low in the range, because the formula leaves more room to " +
        "go up than down. ",
        el("a", {href: "projections.html"}, "How we project"), "."));
    }
    if (used) {
      box.append(el("p", {class: "sl-hint"}, "ODT's table changes every year, but the county " +
        "only takes its values when it's reappraised or updated. The two lines meet in those " +
        "years, and the county keeps the value until the next one. " +
        "We worked this out from ODT's tables and schedule, not from the auditor's records."));
    }
    return box;
  }
})();
