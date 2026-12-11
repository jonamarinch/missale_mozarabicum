// Service worker sin caché (11/12/2026). Sustituye al de Flutter tras `flutter build web --pwa-strategy=none`
// (que lo deja vacío): borra la copia que guardaba la versión anterior (offline-first) y toma el control
// enseguida, así la web siempre muestra la última versión publicada. No intercepta ninguna petición.
// Copiar a build/web/ y build/web_mozarabic/ como flutter_service_worker.js antes de `firebase deploy`.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const clave of await caches.keys()) {
      await caches.delete(clave);
    }
    await self.clients.claim();
  })());
});
