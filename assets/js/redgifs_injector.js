(function () {
  'use strict';

  if (window.__redgiftInjected) {
    if (typeof window.__redgiftRescan === 'function') {
      window.__redgiftRescan();
    }
    return;
  }
  window.__redgiftInjected = true;

  const DOWNLOAD_HANDLER = 'redgiftDownload';
  const FAVORITE_HANDLER = 'redgiftFavorite';

  const state = {
    downloadedIds: new Set(),
    favoriteIds: new Set(),
  };

  function cleanVideoId(raw) {
    if (!raw) return '';
    return String(raw)
      .trim()
      .replace(/^gif[_-]/i, '')
      .replace(/-(mobile|silent|sd|hd)$/i, '')
      .replace(/[^a-zA-Z0-9_-]/g, '');
  }

  function extractMp4Url(video, container) {
    const candidates = [];

    if (video) {
      const sources = video.querySelectorAll('source');
      for (const srcEl of sources) {
        if (srcEl.src) candidates.push(srcEl.src);
        const dataSrc = srcEl.getAttribute('data-src');
        if (dataSrc) candidates.push(dataSrc);
      }
      if (video.currentSrc) candidates.push(video.currentSrc);
      if (video.src) candidates.push(video.src);
      const vDataSrc = video.getAttribute('data-src');
      if (vDataSrc) candidates.push(vDataSrc);
    }

    // Prefer direct http(s) mp4/webm URLs over blob: URLs
    for (const url of candidates) {
      if (/^https?:\/\/.+\.(mp4|m4v|webm)(\?.*)?$/i.test(url)) {
        return url;
      }
    }
    for (const url of candidates) {
      if (/^https?:\/\//i.test(url)) {
        return url;
      }
    }

    // Fallback: derive HD/SD mp4 from poster URL if RedGifs CDN pattern matches
    const poster = extractPosterUrl(video, container);
    if (poster && /^https?:\/\/.+redgifs\.com\/.+\.(jpg|jpeg|png|webp)/i.test(poster)) {
      return poster.replace(/(-poster|-mobile)?\.(jpg|jpeg|png|webp)(\?.*)?$/i, '.mp4');
    }

    return candidates[0] || '';
  }

  function extractPosterUrl(video, container) {
    if (video && video.poster) return video.poster;
    if (container) {
      const img = container.querySelector('img[src*="redgifs"], img[src*="thumbs"]');
      if (img && img.src) return img.src;
    }
    return '';
  }

  function extractVideoId(video, container, mp4Url) {
    if (container) {
      const dataId =
        container.getAttribute('data-feed-item-id') ||
        container.getAttribute('data-gif-id') ||
        container.getAttribute('data-id') ||
        container.id;
      const cleanedAttr = cleanVideoId(dataId);
      if (cleanedAttr && cleanedAttr.length >= 4) {
        return cleanedAttr;
      }

      const watchLink = container.querySelector('a[href*="/watch/"]');
      if (watchLink) {
        const match = watchLink.getAttribute('href').match(/\/watch\/([a-zA-Z0-9_-]+)/);
        if (match && match[1]) return cleanVideoId(match[1]);
      }
    }

    const pathMatch = window.location.pathname.match(/\/watch\/([a-zA-Z0-9_-]+)/);
    if (pathMatch && pathMatch[1]) {
      return cleanVideoId(pathMatch[1]);
    }

    if (mp4Url) {
      try {
        const parsed = new URL(mp4Url);
        const last = parsed.pathname.split('/').pop() || '';
        const stem = last.replace(/\.[^.]+$/, '');
        const cleanedStem = cleanVideoId(stem);
        if (cleanedStem) return cleanedStem;
      } catch (_) {}
    }

    return '';
  }

  function extractTitle(container, videoId) {
    if (container) {
      const titleEl = container.querySelector(
        '[class*="caption"], [class*="title"], [class*="description"], h1, h2, h3'
      );
      if (titleEl && titleEl.textContent) {
        const trimmed = titleEl.textContent.trim();
        if (trimmed) return trimmed.slice(0, 120);
      }
    }
    return videoId || 'RedGifs Video';
  }

  function buildPayload(video, container) {
    const mp4Url = extractMp4Url(video, container);
    const videoId = extractVideoId(video, container, mp4Url);
    const posterUrl = extractPosterUrl(video, container);
    const title = extractTitle(container, videoId);

    return {
      videoId: videoId,
      mp4Url: mp4Url,
      posterUrl: posterUrl,
      referer: window.location.href,
      userAgent: navigator.userAgent,
      cookie: document.cookie || '',
      title: title,
      pageUrl: window.location.href,
    };
  }

  function findCardContainer(video) {
    return (
      video.closest('[data-feed-item-id]') ||
      video.closest('.gifListItem') ||
      video.closest('.player') ||
      video.closest('article') ||
      video.parentElement
    );
  }

  function applyButtonState(bar, videoId) {
    if (!bar) return;
    const dlBtn = bar.querySelector('.redgift-btn-download');
    const favBtn = bar.querySelector('.redgift-btn-favorite');

    const isDownloaded = videoId && state.downloadedIds.has(videoId);
    const isFavorited = videoId && state.favoriteIds.has(videoId);

    if (dlBtn) {
      dlBtn.classList.toggle('is-downloaded', Boolean(isDownloaded));
      dlBtn.textContent = isDownloaded ? '✓ Saved' : '↓ Download';
    }
    if (favBtn) {
      favBtn.classList.toggle('is-favorited', Boolean(isFavorited));
      favBtn.textContent = isFavorited ? '♥ Saved' : '♡ Favorite';
    }
  }

  function callFlutter(handlerName, payload) {
    if (
      window.flutter_inappwebview &&
      typeof window.flutter_inappwebview.callHandler === 'function'
    ) {
      return window.flutter_inappwebview.callHandler(handlerName, payload);
    }
    return Promise.resolve(null);
  }

  function attachControlsToVideo(video) {
    const container = findCardContainer(video);
    if (!container) return;

    const existingBar = container.querySelector(':scope > .redgift-overlay-actions');
    const payloadPreview = buildPayload(video, container);

    if (existingBar) {
      existingBar.dataset.videoId = payloadPreview.videoId || '';
      applyButtonState(existingBar, payloadPreview.videoId);
      return;
    }

    container.classList.add('redgift-card-host');

    const bar = document.createElement('div');
    bar.className = 'redgift-overlay-actions';
    bar.dataset.videoId = payloadPreview.videoId || '';

    const dlBtn = document.createElement('button');
    dlBtn.type = 'button';
    dlBtn.className = 'redgift-btn redgift-btn-download';
    dlBtn.addEventListener('click', function (event) {
      event.preventDefault();
      event.stopPropagation();
      const payload = buildPayload(video, container);
      if (!payload.mp4Url) {
        callFlutter(DOWNLOAD_HANDLER, { error: 'No downloadable video URL detected', ...payload });
        return;
      }
      callFlutter(DOWNLOAD_HANDLER, payload);
    });

    const favBtn = document.createElement('button');
    favBtn.type = 'button';
    favBtn.className = 'redgift-btn redgift-btn-favorite';
    favBtn.addEventListener('click', function (event) {
      event.preventDefault();
      event.stopPropagation();
      const payload = buildPayload(video, container);
      callFlutter(FAVORITE_HANDLER, payload);
    });

    bar.appendChild(dlBtn);
    bar.appendChild(favBtn);
    container.appendChild(bar);
    applyButtonState(bar, payloadPreview.videoId);
  }

  function scanVideos() {
    const videos = document.querySelectorAll('video');
    for (const video of videos) {
      attachControlsToVideo(video);
    }
  }

  function refreshAllButtonStates() {
    const bars = document.querySelectorAll('.redgift-overlay-actions');
    for (const bar of bars) {
      applyButtonState(bar, bar.dataset.videoId || '');
    }
  }

  let scanTimer = null;
  function scheduleScan() {
    if (scanTimer) return;
    scanTimer = window.setTimeout(function () {
      scanTimer = null;
      scanVideos();
    }, 180);
  }

  const observer = new MutationObserver(function () {
    scheduleScan();
  });

  if (document.body) {
    observer.observe(document.body, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ['src', 'poster'],
    });
  }

  window.__redgiftRescan = scanVideos;
  window.__redgiftSyncState = function (downloadedList, favoriteList) {
    state.downloadedIds = new Set(Array.isArray(downloadedList) ? downloadedList : []);
    state.favoriteIds = new Set(Array.isArray(favoriteList) ? favoriteList : []);
    refreshAllButtonStates();
  };

  scanVideos();
})();
