window.__saoMarks = [];
(function () {
  var api = {
    getSettings: function () { return Promise.resolve({ mode: 'full', flashes: true, quality: 'auto', motion: 'full', waitWallpaper: true }); },
    getAppearance: function () { return Promise.resolve({ mode: 'dark', themeId: 'sao-deep-dive', reducedMotion: false, language: 'en' }); },
    onProgress: function (cb) { setTimeout(function () { cb({ stage: 'starting', value: 0.2 }); }, 300); return function () {}; },
    onReady: function (cb) { setTimeout(function () { cb(); }, 1500); return function () {}; },
    onAppearanceChanged: function () { return function () {}; },
    dismiss: function () { window.__dismissedAt = Date.now(); console.info('[mock] dismiss called'); return Promise.resolve(); }
  };
  Object.defineProperty(window, 'mcodeAppearance', { value: api, writable: false, configurable: false });
})();
