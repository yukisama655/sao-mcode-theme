window.__saoMarks = [];
(function () {
  var api = {
    getSettings: function () { return Promise.resolve({ mode: 'full', flashes: true, quality: 'auto', motion: 'full', waitWallpaper: true }); },
    getAppearance: function () { return Promise.resolve({ mode: 'dark', themeId: 'sao-deep-dive', reducedMotion: false, language: 'en' }); },
    onProgress: function (cb) { setTimeout(function () { cb({ stage: 'starting', value: 0.2 }); }, 300); return function () {}; },
    onReady: function (cb) { setTimeout(function () { cb(); }, 1500); return function () {}; },
    // App gui 'appearance' khi no publish ngoai hinh (nen + theme) xong.
    onAppearanceChanged: function (cb) { setTimeout(function () { cb({ mode: 'dark', themeId: 'sao-deep-dive', reducedMotion: false, language: 'en' }); }, 3000); return function () {}; },
    dismiss: function () { window.__dismissedAt = Date.now(); console.info('[mock] dismiss called'); return Promise.resolve(); }
  };
  Object.defineProperty(window, 'mcodeAppearance', { value: api, writable: false, configurable: false });
})();
