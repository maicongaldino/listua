/* Listua Web — Alternador de tema Atlântico (essencial, sem rastreamento) */
(function () {
  const STORAGE_KEY = 'listua_theme';

  function getSavedTheme() {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved === 'light' || saved === 'dark') return saved;
    } catch (_) {}
    return 'dark';
  }

  function applyTheme(theme) {
    document.documentElement.setAttribute('data-theme', theme);
    try {
      localStorage.setItem(STORAGE_KEY, theme);
    } catch (_) {}

    const btn = document.getElementById('theme-toggle');
    if (!btn) return;

    const isDark = theme === 'dark';
    btn.setAttribute(
      'aria-label',
      isDark ? 'Mudar para tema claro cinza suave' : 'Mudar para tema escuro Atlântico'
    );
    btn.setAttribute(
      'title',
      isDark ? 'Tema claro cinza suave' : 'Tema escuro Atlântico'
    );
    btn.innerHTML = isDark
      ? '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41"/></svg>'
      : '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/></svg>';
  }

  function getAppBaseUrl() {
    const host = (window.location && window.location.hostname || '').toLowerCase();
    if (host.endsWith('.listua-web.pages.dev')) {
      const prefix = host.slice(0, -'.listua-web.pages.dev'.length);
      return 'https://' + prefix + '.listua-app.pages.dev';
    }
    if (host === 'listua-web.pages.dev') {
      return 'https://listua-app.pages.dev';
    }
    return 'https://app.listua.app';
  }

  function applyAppLinks() {
    const baseUrl = getAppBaseUrl();
    document.querySelectorAll('a[data-listua-app-link]').forEach(function (anchor) {
      const suffix = anchor.getAttribute('data-listua-app-path') || '';
      anchor.setAttribute('href', baseUrl + suffix);
    });
  }

  function getApiBaseUrl() {
    const host = (window.location && window.location.hostname || '').toLowerCase();
    if (host === 'localhost' || host === '127.0.0.1') {
      return 'http://localhost:5000';
    }
    return 'https://p01--listua-api-homologacao--cv7v5bkxv95g.code.run';
  }

  window.ListuaUrls = {
    getAppBaseUrl: getAppBaseUrl,
    getApiBaseUrl: getApiBaseUrl
  };

  window.ListuaTheme = {
    toggle: function () {
      const current = document.documentElement.getAttribute('data-theme') || 'dark';
      applyTheme(current === 'dark' ? 'light' : 'dark');
    }
  };

  applyTheme(getSavedTheme());

  document.addEventListener('DOMContentLoaded', function () {
    applyTheme(getSavedTheme());
    applyAppLinks();
    const btn = document.getElementById('theme-toggle');
    if (btn) {
      btn.addEventListener('click', window.ListuaTheme.toggle);
    }
  });
})();
