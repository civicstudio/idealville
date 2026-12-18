// Site-wide search. Reads /search.json once, then filters in the browser.
// Every word of the query must appear in an entry; a match in the title ranks first.
(function () {
  var form = document.querySelector("[data-search-form]");
  if (!form) return;

  var input = form.querySelector("input[name='q']");
  var status = document.querySelector("[data-search-status]");
  var list = document.querySelector("[data-search-results]");
  var index = [];

  function words(text) {
    return (text || "").toLowerCase().match(/[a-z0-9]+/g) || [];
  }

  function score(entry, terms) {
    var title = entry.title.toLowerCase();
    var body = (entry.summary + " " + entry.keywords + " " + entry.type).toLowerCase();
    var total = 0;
    for (var i = 0; i < terms.length; i++) {
      if (title.indexOf(terms[i]) !== -1) total += 3;
      else if (body.indexOf(terms[i]) !== -1) total += 1;
      else return 0;
    }
    return total;
  }

  function render(query) {
    var terms = words(query);
    list.textContent = "";
    if (terms.length === 0) {
      status.textContent = "Type a word or two, such as “water bill” or “pothole”.";
      return;
    }
    var found = index
      .map(function (entry) { return { entry: entry, score: score(entry, terms) }; })
      .filter(function (match) { return match.score > 0; })
      .sort(function (a, b) { return b.score - a.score; });

    status.textContent = found.length === 0
      ? "No results for “" + query + "”. Try a different word, or contact the city."
      : found.length + (found.length === 1 ? " result" : " results") + " for “" + query + "”";

    found.forEach(function (match) {
      var item = document.createElement("li");
      item.className = "py-5";
      var type = document.createElement("p");
      type.className = "text-xs font-bold uppercase tracking-wide text-gray-700";
      type.textContent = match.entry.type;
      var link = document.createElement("a");
      link.href = match.entry.url;
      link.className = "mt-1 block text-lg font-semibold text-primary-800 underline hover:text-primary-600";
      link.textContent = match.entry.title;
      var summary = document.createElement("p");
      summary.className = "mt-1 text-base text-gray-700";
      summary.textContent = match.entry.summary;
      item.appendChild(type);
      item.appendChild(link);
      item.appendChild(summary);
      list.appendChild(item);
    });
  }

  form.addEventListener("submit", function (event) {
    event.preventDefault();
    var query = input.value.trim();
    history.replaceState(null, "", query ? "?q=" + encodeURIComponent(query) : location.pathname);
    render(query);
  });

  var initial = new URLSearchParams(location.search).get("q") || "";
  input.value = initial;
  status.textContent = "Loading the search index…";
  fetch(form.dataset.searchIndex)
    .then(function (response) { return response.json(); })
    .then(function (entries) { index = entries; render(initial.trim()); })
    .catch(function () { status.textContent = "Search is unavailable right now. Browse the services and departments instead."; });
})();
