/// The JavaScript channel the ERP page talks to the app on.
const pageChannel = 'StaffPhone';

/// Runs in every ERP page. A web view has no downloads, no print, no pull to
/// refresh and an unreliable clipboard; these few lines hand them to the app.
const pageScript = r'''
(function () {
  if (window.__staffPhone) return;
  var send = function (data) { window.StaffPhone.postMessage(JSON.stringify(data)); };

  var name = function (header, url) {
    var m = /filename\*=(?:UTF-8'')?([^;]+)/i.exec(header || '');
    if (m) { try { return decodeURIComponent(m[1].replace(/"/g, '').trim()); } catch (e) {} }
    m = /filename="?([^";]+)"?/i.exec(header || '');
    if (m) return m[1].trim();
    return decodeURIComponent((url.split(/[?#]/)[0].split('/').pop()) || 'file');
  };

  var give = function (blob, fileName) {
    if (blob.size > 25 * 1024 * 1024) { send({ type: 'fail' }); return; }
    var reader = new FileReader();
    reader.onload = function () {
      send({
        type: 'file',
        name: fileName,
        mime: (blob.type || 'application/octet-stream').split(';')[0],
        data: String(reader.result).split(',')[1] || ''
      });
    };
    reader.onerror = function () { send({ type: 'fail' }); };
    reader.readAsDataURL(blob);
  };

  // An ERP address that looks like a file: only the answer tells.
  var fetchFile = function (url) {
    fetch(url, { credentials: 'same-origin' }).then(function (res) {
      var type = res.headers.get('Content-Type') || '';
      var how = res.headers.get('Content-Disposition') || '';
      var attached = /^\s*attachment/i.test(how);
      if (!res.ok || (!attached && /^(text\/html|image\/)/i.test(type))) {
        send({ type: 'open', url: url });
        return;
      }
      return res.blob().then(function (blob) { give(blob, name(how, url)); });
    }).catch(function () { send({ type: 'fail' }); });
  };

  // Files the page makes itself (Livewire downloads, the network diagram).
  var madeHere = function (a) {
    if (!a || !a.hasAttribute('download') || !/^(blob|data):/i.test(a.href)) return false;
    var fileName = a.getAttribute('download') || 'file';
    fetch(a.href).then(function (r) { return r.blob(); })
      .then(function (blob) { give(blob, fileName); })
      .catch(function () { send({ type: 'fail' }); });
    return true;
  };
  var click = HTMLAnchorElement.prototype.click;
  HTMLAnchorElement.prototype.click = function () {
    if (!madeHere(this)) click.call(this);
  };
  document.addEventListener('click', function (e) {
    var a = e.target && e.target.closest ? e.target.closest('a[download]') : null;
    if (madeHere(a)) e.preventDefault();
  }, true);

  window.print = function () { send({ type: 'print' }); };

  try {
    var writeText = function (text) {
      send({ type: 'copy', text: String(text) });
      return Promise.resolve();
    };
    if (navigator.clipboard) navigator.clipboard.writeText = writeText;
    else Object.defineProperty(navigator, 'clipboard', { value: { writeText: writeText } });
  } catch (e) {}

  // Pull down at the top of the page to load it again. Not on a map, inside
  // something scrolled, or once something was typed: a reload would lose it.
  var typed = false;
  var from = null;
  document.addEventListener('input', function () { typed = true; }, true);
  document.addEventListener('touchstart', function (e) {
    from = null;
    if (typed || e.touches.length !== 1 || window.scrollY > 0) return;
    for (var el = e.target; el && el !== document.body && el.nodeType === 1; el = el.parentElement) {
      if (el.scrollTop > 0 || /^(INPUT|TEXTAREA|SELECT|CANVAS)$/.test(el.tagName)) return;
      if (el.matches('.leaflet-container, [role="dialog"], [data-sidebar-scroll]')) return;
      if (getComputedStyle(el).position === 'fixed') return;
    }
    from = { x: e.touches[0].clientX, y: e.touches[0].clientY };
  }, { passive: true });
  document.addEventListener('touchend', function (e) {
    if (!from) return;
    var t = e.changedTouches[0];
    var pulled = t.clientY - from.y > 140 && Math.abs(t.clientX - from.x) < 60;
    from = null;
    if (pulled && window.scrollY <= 0) send({ type: 'refresh' });
  }, { passive: true });

  // The phone's scanner, for the ERP's scan buttons (its scanner.js).
  var waiting = null;
  var scan = function () {
    if (waiting) waiting(null);
    return new Promise(function (done) { waiting = done; send({ type: 'scan' }); });
  };
  var scanned = function (code) {
    var done = waiting;
    waiting = null;
    if (done) done(code);
  };

  window.__staffPhone = { file: fetchFile, scan: scan, scanned: scanned };
})();
''';
