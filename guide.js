// Marks the current section in the guide's contents list
(function () {
  var items = [].slice.call(document.querySelectorAll('.guide .toc li'));
  var heads = items.map(function (li) {
    return document.getElementById(li.querySelector('a').getAttribute('href').slice(1));
  });
  if (!items.length || heads.indexOf(null) > -1) return;
  var queued = false;
  function update() {
    queued = false;
    var now = -1;
    heads.forEach(function (h, i) { if (h.getBoundingClientRect().top < 160) now = i; });
    items.forEach(function (li, i) {
      li.classList.toggle('done', i < now);
      li.classList.toggle('on', i === now);
    });
  }
  window.addEventListener('scroll', function () {
    if (!queued) { queued = true; requestAnimationFrame(update); }
  }, { passive: true });
  update();
})();
