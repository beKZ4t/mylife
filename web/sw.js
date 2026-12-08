// Офлайн-режим MyLife: сначала сеть, при её отсутствии — кэш.
// Так обновления приходят сразу, а без интернета приложение открывается
// из последней загруженной версии. Данные пользователя здесь не хранятся —
// они в базе браузера (IndexedDB/OPFS).
const CACHE = 'mylife-v1';

self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (!url.protocol.startsWith('http')) return;
  event.respondWith(
    fetch(req)
      .then((res) => {
        if (res && (res.ok || res.type === 'opaque')) {
          const copy = res.clone();
          caches.open(CACHE).then((c) => c.put(req, copy));
        }
        return res;
      })
      .catch(() =>
        caches.match(req, { ignoreSearch: req.mode === 'navigate' }).then(
          (hit) => hit || (req.mode === 'navigate' ? caches.match('./') : undefined) || Response.error(),
        ),
      ),
  );
});
