// Retire the legacy static editor's cached app shell without deleting any notes,
// IndexedDB workspaces, settings, or other browser-local data.
self.addEventListener('install',e=>e.waitUntil(self.skipWaiting()));
self.addEventListener('activate',e=>e.waitUntil((async()=>{
 for(const key of await caches.keys())if(key.startsWith('floatnote-notepad-web-'))await caches.delete(key);
 await self.clients.claim();
})()));
// The GitHub Pages launcher is intentionally network-only; the cloud app
// manages its own service worker, storage and offline editing separately.
