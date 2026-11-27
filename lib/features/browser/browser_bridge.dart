import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/settings/app_settings.dart';

class BrowserBridge {
  static const String redgifsHomeUrl = 'https://www.redgifs.com/';
  static const String redgifsLoginUrl = 'https://www.redgifs.com/login';

  static const String _jsAssetPath = 'assets/js/redgifs_injector.js';
  static const String _cssAssetPath = 'assets/css/redgifs_overlay.css';

  String? _cachedJs;
  String? _cachedCss;

  Future<String> loadInjectorScript({bool forceReload = false}) async {
    if (forceReload) _cachedJs = null;
    return _cachedJs ??= await rootBundle.loadString(_jsAssetPath);
  }

  Future<String> loadOverlayCss({bool forceReload = false}) async {
    if (forceReload) _cachedCss = null;
    return _cachedCss ??= await rootBundle.loadString(_cssAssetPath);
  }

  String buildInjectStyleJs(String css) {
    final cssJson = jsonEncode(css);
    return '(function(){'
        'const id = "redgift-overlay-style";'
        'let style = document.getElementById(id);'
        'if (!style) {'
        '  style = document.createElement("style");'
        '  style.id = id;'
        '  (document.head || document.documentElement).appendChild(style);'
        '}'
        'style.textContent = $cssJson;'
        '})();';
  }

  String buildExtractActiveMediaJs() {
    return '(function(){'
        'if (typeof window.__redgiftExtractActiveMedia !== "function") {'
        '  return JSON.stringify({error: "Page script not ready yet"});'
        '}'
        'return JSON.stringify(window.__redgiftExtractActiveMedia());'
        '})();';
  }

  String buildReadSessionJs() {
    return r'''
(function() {
  let isLoggedIn = false;
  let username = null;

  function isGuestName(name) {
    if (typeof name !== 'string') return true;
    const lower = name.trim().toLowerCase();
    return !lower ||
      lower === 'guest' ||
      lower === 'temporary' ||
      lower.startsWith('client/') ||
      lower.includes('/');
  }

  function pickName(obj) {
    if (!obj || typeof obj !== 'object') return null;
    for (const candidate of [
      obj.username,
      obj.userName,
      obj.name,
      obj.user?.username,
      obj.profile?.username,
      obj.data?.username,
    ]) {
      if (typeof candidate === 'string' && !isGuestName(candidate)) {
        return candidate.trim();
      }
    }
    return null;
  }

  function decodeJwtSub(raw) {
    if (typeof raw !== 'string') return null;
    const parts = raw.trim().split('.');
    if (parts.length !== 3) return null;
    try {
      const b64 = parts[1].replace(/-/g, '+').replace(/_/g, '/');
      const padded = b64 + '='.repeat((4 - (b64.length % 4)) % 4);
      const payload = JSON.parse(atob(padded));
      const sub = typeof payload?.sub === 'string' ? payload.sub.trim() : '';
      const isTemp = payload?.isTemporary === true ||
        payload?.temporary === true ||
        isGuestName(sub);
      return isTemp ? null : sub;
    } catch (_) {
      return null;
    }
  }

  try {
    const rawUser = window.localStorage?.getItem('user_data');
    if (rawUser) {
      const parsedUser = JSON.parse(rawUser);
      const name = pickName(parsedUser);
      if (name) {
        isLoggedIn = true;
        username = name;
      }
    }

    if (!isLoggedIn) {
      const rawSession = window.localStorage?.getItem('session_data');
      if (rawSession) {
        const parsedSession = JSON.parse(rawSession);
        const name =
          pickName(parsedSession) ||
          decodeJwtSub(parsedSession?.token) ||
          decodeJwtSub(parsedSession?.accessToken) ||
          decodeJwtSub(parsedSession?.access_token);
        if (name) {
          isLoggedIn = true;
          username = name;
        }
      }
    }
  } catch (_) {}

  return JSON.stringify({ isLoggedIn: isLoggedIn, username: username });
})();
''';
  }

  String buildClearWebStorageJs() {
    return '(function(){'
        'try { localStorage.clear(); } catch (_) {}'
        'try { sessionStorage.clear(); } catch (_) {}'
        '})();';
  }

  String buildApplyHideOptionsJs(Set<PageHideOption> hiddenOptions) {
    final allClasses = jsonEncode(
      PageHideOption.values.map((e) => e.cssClass).toList(),
    );
    final activeClasses = jsonEncode(
      hiddenOptions.map((e) => e.cssClass).toList(),
    );
    return '(function(){'
        'const root = document.documentElement;'
        'if (!root) return;'
        'const all = $allClasses;'
        'const active = new Set($activeClasses);'
        'for (const cls of all) { root.classList.toggle(cls, active.has(cls)); }'
        '})();';
  }

  String buildDomSnapshotJs() {
    return r'''
(function() {
  const vw = window.innerWidth || 0;
  const vh = window.innerHeight || 0;

  function describeEl(el) {
    const rect = el.getBoundingClientRect();
    const style = window.getComputedStyle(el);
    const cls = typeof el.className === 'string'
      ? el.className.trim().split(/\s+/).filter(Boolean).slice(0, 8)
      : [];
    return {
      tag: el.tagName.toLowerCase(),
      id: el.id || null,
      classes: cls,
      role: el.getAttribute('role') || null,
      ariaLabel: el.getAttribute('aria-label') || null,
      testId: el.getAttribute('data-testid') || el.getAttribute('data-test-id') || null,
      position: style.position,
      rect: {
        x: Math.round(rect.x),
        y: Math.round(rect.y),
        w: Math.round(rect.width),
        h: Math.round(rect.height),
      },
      textPreview: (el.innerText || '').trim().replace(/\s+/g, ' ').slice(0, 100),
    };
  }

  const seen = new Set();
  const landmarks = [];
  const selectors = [
    'header', 'nav', 'aside', 'footer', 'main',
    '[role="banner"]', '[role="navigation"]', '[role="complementary"]',
    '[class*="header" i]', '[class*="navbar" i]', '[class*="sidebar" i]',
    '[class*="sideNav" i]', '[class*="banner" i]', '[class*="promo" i]',
    '[class*="ad" i]', '[class*="comment" i]', '[class*="caption" i]',
    '[class*="tag" i]', '[class*="footer" i]', '[class*="modal" i]'
  ];

  for (const sel of selectors) {
    let nodes = [];
    try { nodes = document.querySelectorAll(sel); } catch (_) {}
    for (const el of nodes) {
      if (seen.has(el) || landmarks.length >= 120) continue;
      const rect = el.getBoundingClientRect();
      if (rect.width < 10 || rect.height < 10) continue;
      seen.add(el);
      landmarks.push(describeEl(el));
    }
  }

  return JSON.stringify({
    capturedAt: new Date().toISOString(),
    url: window.location.href,
    title: document.title,
    viewport: { width: vw, height: vh },
    activeRedgiftClasses: Array.from(document.documentElement.classList)
      .filter(c => c.startsWith('redgift-')),
    localStorageKeys: window.localStorage ? Object.keys(window.localStorage) : [],
    landmarkCount: landmarks.length,
    landmarks: landmarks,
    html: document.documentElement ? document.documentElement.outerHTML : '',
  });
})();
''';
  }
}
