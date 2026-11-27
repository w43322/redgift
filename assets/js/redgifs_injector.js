(function () {
  'use strict';

  function cleanMediaId(raw) {
    if (!raw) return '';
    return String(raw)
      .trim()
      .replace(/^gif[_-]/i, '')
      .replace(/-(mobile|silent|sd|hd|large|small|poster)$/i, '')
      .replace(/[^a-zA-Z0-9_-]/g, '');
  }

  function extractVideoUrl(video, container) {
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

    const poster = extractPosterUrl(video, container);
    if (poster && /^https?:\/\/.+redgifs\.com\/.+\.(jpg|jpeg|png|webp)/i.test(poster)) {
      return poster.replace(/(-poster|-mobile|-large|-small)?\.(jpg|jpeg|png|webp)(\?.*)?$/i, '.mp4');
    }

    return candidates[0] || '';
  }

  function extractImageElement(container) {
    if (!container) return null;
    const direct = container.querySelector(
      '.ImageGif img.ImageGif-Thumbnail, .ImageGif img[src], .TapTracker img[src]'
    );
    if (direct && direct.src) return direct;

    const imgs = container.querySelectorAll('img[src]');
    let best = null;
    let bestArea = 0;
    for (const img of imgs) {
      if (img.closest('.GifPreview-BackdropWrap') || img.closest('.userAvatar') || img.closest('.userInfo')) {
        continue;
      }
      const src = img.currentSrc || img.src || '';
      if (!/^https?:\/\//i.test(src)) continue;
      if (/userpic|avatar|logo/i.test(src)) continue;
      const rect = img.getBoundingClientRect();
      const area = rect.width * rect.height;
      if (area > bestArea) {
        bestArea = area;
        best = img;
      }
    }
    return best;
  }

  function extractPosterUrl(video, container) {
    if (video && video.poster) return video.poster;
    if (container) {
      const backdrop = container.querySelector('.GifPreview-BackdropWrap img[src]');
      if (backdrop && backdrop.src) return backdrop.src;
      const img = container.querySelector('img[src*="redgifs"], img[src*="thumbs"]');
      if (img && img.src) return img.src;
    }
    return '';
  }

  function extractMediaId(container, mediaUrl) {
    if (container) {
      const dataId =
        container.getAttribute('data-feed-item-id') ||
        container.getAttribute('data-gif-id') ||
        container.getAttribute('data-id') ||
        container.id;
      const cleanedAttr = cleanMediaId(dataId);
      if (cleanedAttr && cleanedAttr.length >= 4 && !cleanedAttr.startsWith('feed-module')) {
        return cleanedAttr;
      }

      const watchLink = container.querySelector('a[href*="/watch/"]');
      if (watchLink) {
        const match = watchLink.getAttribute('href').match(/\/watch\/([a-zA-Z0-9_-]+)/);
        if (match && match[1]) return cleanMediaId(match[1]);
      }
    }

    const pathMatch = window.location.pathname.match(/\/watch\/([a-zA-Z0-9_-]+)/);
    if (pathMatch && pathMatch[1]) {
      return cleanMediaId(pathMatch[1]);
    }

    if (mediaUrl) {
      try {
        const parsed = new URL(mediaUrl);
        const last = parsed.pathname.split('/').pop() || '';
        const stem = last.replace(/\.[^.]+$/, '');
        const cleanedStem = cleanMediaId(stem);
        if (cleanedStem) return cleanedStem;
      } catch (_) {}
    }

    return '';
  }

  function extractTitle(container, imgEl, mediaId) {
    if (container) {
      const titleEl = container.querySelector(
        '[class*="caption"], [class*="title"], [class*="description"], h1, h2, h3'
      );
      if (titleEl && titleEl.textContent) {
        const trimmed = titleEl.textContent.trim();
        if (trimmed) return trimmed.slice(0, 120);
      }
    }
    if (imgEl && imgEl.alt) {
      const trimmed = imgEl.alt.trim();
      if (trimmed) return trimmed.slice(0, 120);
    }
    return mediaId || 'RedGifs Media';
  }

  function computeVisibleArea(rect) {
    const vw = window.innerWidth || document.documentElement.clientWidth || 0;
    const vh = window.innerHeight || document.documentElement.clientHeight || 0;
    const left = Math.max(0, rect.left);
    const right = Math.min(vw, rect.right);
    const top = Math.max(0, rect.top);
    const bottom = Math.min(vh, rect.bottom);
    if (right <= left || bottom <= top) return 0;
    return (right - left) * (bottom - top);
  }

  function isElementVisible(el) {
    if (!el) return false;
    const style = window.getComputedStyle(el);
    if (style.display === 'none' || style.visibility === 'hidden' || style.opacity === '0') {
      return false;
    }
    const rect = el.getBoundingClientRect();
    return rect.width >= 40 && rect.height >= 40 && computeVisibleArea(rect) > 0;
  }

  function findActivePlayerContainer() {
    const candidates = new Set();
    const primaryNodes = document.querySelectorAll('.GifPreview[data-feed-item-id], .player');
    for (const node of primaryNodes) {
      if (
        node.classList.contains('StreamateCameraDispatcher') ||
        node.getAttribute('data-redgift-kind') === 'live-cam' ||
        node.getAttribute('data-redgift-kind') === 'feed-ad' ||
        node.closest('[data-redgift-kind="live-cam"]') ||
        node.closest('[data-redgift-kind="feed-ad"]')
      ) {
        continue;
      }
      if (!isElementVisible(node)) continue;
      const hasVideo = Boolean(node.querySelector('video'));
      const hasImage = Boolean(extractImageElement(node));
      if (!hasVideo && !hasImage) continue;
      candidates.add(node);
    }

    // Fallback: standalone video or ImageGif not wrapped in .GifPreview
    if (candidates.size === 0) {
      for (const el of document.querySelectorAll('video, .ImageGif')) {
        if (isElementVisible(el)) {
          candidates.add(el.closest('[data-feed-item-id]') || el.parentElement || el);
        }
      }
    }

    const vh = window.innerHeight || 1;
    const centerY = vh / 2;
    let bestEl = null;
    let bestScore = -1;

    for (const el of candidates) {
      const rect = el.getBoundingClientRect();
      const visibleArea = computeVisibleArea(rect);
      if (visibleArea <= 0) continue;

      const elCenterY = (rect.top + rect.bottom) / 2;
      const centerBonus = Math.max(0, 1 - Math.abs(elCenterY - centerY) / vh) * 200000;
      const video = el.querySelector('video');
      const playingBonus = video && !video.paused && video.readyState >= 2 ? 400000 : 0;
      const fullscreenBonus = el.querySelector('.fullScreenNavWrap') ? 150000 : 0;

      const score = visibleArea + centerBonus + playingBonus + fullscreenBonus;
      if (score > bestScore) {
        bestScore = score;
        bestEl = el;
      }
    }

    return bestEl;
  }

  function computeVisibleRect(el) {
    const raw = el.getBoundingClientRect();
    let rLeft = raw.left;
    let rTop = raw.top;
    let rWidth = raw.width;
    let rHeight = raw.height;

    // Account for object-fit: contain letterboxing inside <video> / <img> elements.
    const isVideo = el.tagName === 'VIDEO';
    const isImage = el.tagName === 'IMG';
    if ((isVideo || isImage) && rWidth > 0 && rHeight > 0) {
      const natW = isVideo ? (el.videoWidth || 0) : (el.naturalWidth || 0);
      const natH = isVideo ? (el.videoHeight || 0) : (el.naturalHeight || 0);
      const objectFit = (window.getComputedStyle(el).objectFit || (isVideo ? 'contain' : 'fill')).toLowerCase();
      if (natW > 0 && natH > 0 && (objectFit === 'contain' || objectFit === 'scale-down')) {
        const boxRatio = rWidth / rHeight;
        const mediaRatio = natW / natH;
        if (mediaRatio < boxRatio) {
          const fittedW = rHeight * mediaRatio;
          rLeft = raw.left + (rWidth - fittedW) / 2;
          rWidth = fittedW;
        } else if (mediaRatio > boxRatio) {
          const fittedH = rWidth / mediaRatio;
          rTop = raw.top + (rHeight - fittedH) / 2;
          rHeight = fittedH;
        }
      }
    }

    const vw = window.innerWidth || document.documentElement.clientWidth || 0;
    const vh = window.innerHeight || document.documentElement.clientHeight || 0;
    const left = Math.max(0, rLeft);
    const top = Math.max(0, rTop);
    const right = Math.min(vw, rLeft + rWidth);
    const bottom = Math.min(vh, rTop + rHeight);
    return {
      left: Math.round(left),
      top: Math.round(top),
      width: Math.max(40, Math.round(right - left)),
      height: Math.max(40, Math.round(bottom - top)),
    };
  }

  function pickRectTarget(container) {
    const video = container.querySelector('video');
    if (video) {
      const vr = video.getBoundingClientRect();
      if (vr.width >= 40 && vr.height >= 40 && computeVisibleArea(vr) > 0) {
        return video;
      }
    }
    const imgEl = extractImageElement(container);
    if (imgEl) {
      const ir = imgEl.getBoundingClientRect();
      if (ir.width >= 40 && ir.height >= 40 && computeVisibleArea(ir) > 0) {
        return imgEl;
      }
    }
    return container;
  }

  function parseCompactCount(raw) {
    if (!raw) return null;
    const text = String(raw).trim().replace(/,/g, '').toUpperCase();
    const m = text.match(/(\d+(?:\.\d+)?)\s*([KMB])?/);
    if (!m) return null;
    const num = parseFloat(m[1]);
    if (Number.isNaN(num)) return null;
    const mult = m[2] === 'B' ? 1e9 : m[2] === 'M' ? 1e6 : m[2] === 'K' ? 1e3 : 1;
    return Math.round(num * mult);
  }

  function extractDomMetadata(container, video, imgEl) {
    let creatorUsername = null;
    let creatorProfileUrl = null;
    let creatorAvatarUrl = null;
    let creatorVerified = false;
    let description = null;
    const tags = [];
    let views = null;
    let likes = null;

    if (container) {
      const userLink = container.querySelector('.userAvatar[href*="/users/"], a[href*="/users/"]');
      if (userLink) {
        const href = userLink.getAttribute('href') || '';
        creatorProfileUrl = href.startsWith('http') ? href : ('https://www.redgifs.com' + href);
        const m = href.match(/\/users\/([^/?#]+)/i);
        if (m && m[1]) creatorUsername = decodeURIComponent(m[1]);
        const avatarImg = userLink.querySelector('img[src]');
        if (avatarImg && avatarImg.src) creatorAvatarUrl = avatarImg.src;
      }
      const userNameEl = container.querySelector('.userName');
      if (!creatorUsername && userNameEl && userNameEl.textContent) {
        creatorUsername = userNameEl.textContent.trim();
      }
      creatorVerified = Boolean(container.querySelector('.VerifiedIcon, .verifiedUser'));

      const descEl = container.querySelector('.descriptionText, .description');
      if (descEl && descEl.textContent) {
        description = descEl.textContent.trim();
        for (const match of description.matchAll(/#([a-zA-Z0-9_]+)/g)) {
          if (match[1] && !tags.includes(match[1])) tags.push(match[1]);
        }
      }

      const viewEl = container.querySelector('.ViewButton-Label, .ViewButton');
      if (viewEl) {
        views = parseCompactCount(viewEl.getAttribute('title') || viewEl.textContent);
      }
      const likeEl = container.querySelector('.LikeButton .label, .LikeButton');
      if (likeEl) {
        likes = parseCompactCount(likeEl.textContent);
      }
    }

    const width = video ? (video.videoWidth || null) : (imgEl ? (imgEl.naturalWidth || null) : null);
    const height = video ? (video.videoHeight || null) : (imgEl ? (imgEl.naturalHeight || null) : null);
    const duration = video && Number.isFinite(video.duration) && video.duration > 0 ? video.duration : null;

    return {
      creatorUsername: creatorUsername,
      creatorProfileUrl: creatorProfileUrl,
      creatorAvatarUrl: creatorAvatarUrl,
      creatorVerified: creatorVerified,
      description: description,
      tags: tags,
      views: views,
      likes: likes,
      width: width,
      height: height,
      duration: duration,
    };
  }

  function extractActiveMedia() {
    const container = findActivePlayerContainer();
    if (!container) {
      return { error: 'No active video or image player found on this page' };
    }

    const rectTarget = pickRectTarget(container);
    const rect = computeVisibleRect(rectTarget);

    const video = container.querySelector('video');
    if (video) {
      const mp4Url = extractVideoUrl(video, container);
      if (!mp4Url) {
        return { error: 'Could not detect video URL from active player' };
      }
      const videoId = extractMediaId(container, mp4Url);
      const posterUrl = extractPosterUrl(video, container);
      const title = extractTitle(container, null, videoId);
      const meta = extractDomMetadata(container, video, null);
      return {
        mediaType: 'video',
        videoId: videoId,
        mp4Url: mp4Url,
        posterUrl: posterUrl,
        referer: window.location.href,
        userAgent: navigator.userAgent,
        cookie: document.cookie || '',
        title: title,
        pageUrl: window.location.href,
        watchUrl: videoId ? ('https://www.redgifs.com/watch/' + videoId) : window.location.href,
        rect: rect,
        ...meta,
      };
    }

    const imgEl = extractImageElement(container);
    if (imgEl && (imgEl.currentSrc || imgEl.src)) {
      const imageUrl = imgEl.currentSrc || imgEl.src;
      const mediaId = extractMediaId(container, imageUrl);
      const posterUrl = extractPosterUrl(null, container) || imageUrl;
      const title = extractTitle(container, imgEl, mediaId);
      const meta = extractDomMetadata(container, null, imgEl);
      return {
        mediaType: 'image',
        videoId: mediaId,
        mp4Url: imageUrl,
        posterUrl: posterUrl,
        referer: window.location.href,
        userAgent: navigator.userAgent,
        cookie: document.cookie || '',
        title: title,
        pageUrl: window.location.href,
        watchUrl: mediaId ? ('https://www.redgifs.com/watch/' + mediaId) : window.location.href,
        rect: rect,
        ...meta,
      };
    }

    return { error: 'No downloadable video or image detected in active player' };
  }

  function tagHideableElements() {
    // 1. Tag top nav promo tabs ("Watch Live Sex" / "AI Porn")
    const topButtons = document.querySelectorAll('.topNav button.aTab');
    for (const btn of topButtons) {
      const wrap = btn.parentElement && btn.parentElement.parentElement &&
          btn.parentElement.parentElement.classList.contains('topNav-wrap')
        ? btn.parentElement
        : btn;
      wrap.setAttribute('data-redgift-kind', 'top-promo-tab');
    }

    // 2. Tag dynamic external-link feed ads and live-cam cards (rgcams)
    const feedItems = document.querySelectorAll('[data-feed-item-id], .FeedModule, .GifPreview');
    for (const item of feedItems) {
      const moduleType = (item.getAttribute('data-feed-module-type') || '').toLowerCase();
      if (moduleType === 'live-cam') {
        item.setAttribute('data-redgift-kind', 'live-cam');
        continue;
      }
      if (moduleType === 'boost' || moduleType === 'promotion') {
        continue;
      }

      const links = item.querySelectorAll('a[href]');
      let isLiveCamLink = false;
      let isAdLink = false;
      for (const a of links) {
        const href = (a.getAttribute('href') || '').toLowerCase();
        if (href.includes('rgcams') || href.includes('streamate')) {
          isLiveCamLink = true;
          break;
        }
        if (
          href.includes('clickcandy') ||
          href.includes('candy.ai') ||
          href.includes('exoclick') ||
          href.includes('trafficjunky') ||
          href.includes('juicyads') ||
          (a.getAttribute('rel') || '').toLowerCase().includes('sponsored')
        ) {
          isAdLink = true;
        }
      }

      const text = (item.textContent || '').toLowerCase();
      if (
        isLiveCamLink ||
        (text.includes('online now') && text.includes('join live')) ||
        item.querySelector('.StreamateCameraDispatcher')
      ) {
        item.setAttribute('data-redgift-kind', 'live-cam');
        continue;
      }

      if (
        isAdLink ||
        text.includes('candy ai') ||
        text.includes('candy.ai') ||
        text.includes('try the future of porn') ||
        text.includes('ai girlfriend') ||
        /\bsponsored\b/i.test(text)
      ) {
        item.setAttribute('data-redgift-kind', 'feed-ad');
      }
    }
  }

  // Remove any stale overlay bars left from earlier hot reloads.
  for (const stale of document.querySelectorAll('.redgift-overlay-actions')) {
    stale.remove();
  }

  window.__redgiftExtractActiveMedia = extractActiveMedia;
  window.__redgiftRescan = tagHideableElements;

  if (!window.__redgiftObserverAttached) {
    window.__redgiftObserverAttached = true;
    let scanTimer = null;
    const observer = new MutationObserver(function () {
      if (scanTimer) return;
      scanTimer = window.setTimeout(function () {
        scanTimer = null;
        tagHideableElements();
      }, 180);
    });

    if (document.body) {
      observer.observe(document.body, {
        childList: true,
        subtree: true,
      });
    }
  }

  tagHideableElements();
})();
