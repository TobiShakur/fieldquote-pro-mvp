(function () {
  var dismissed = false;
  function dismissLoader() {
    if (dismissed) return;
    dismissed = true;
    var el = document.getElementById('initial-loader');
    if (!el) return;
    el.classList.add('is-dismissed');
    window.setTimeout(function () {
      if (el.parentNode) el.parentNode.removeChild(el);
    }, 420);
  }

  window.addEventListener('app-ready', dismissLoader, { once: true });
  window.setTimeout(dismissLoader, 4000);
})();
