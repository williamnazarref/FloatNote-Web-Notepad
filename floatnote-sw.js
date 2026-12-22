const CACHE='floatnote-notepad-web-v3-static-20261223';
const APP_FILES=['./index.html','./manifest.webmanifest','./icon-192.png','./icon-512.png'];
self.addEventListener('install',event=>event.waitUntil(caches.open(CACHE).then(cache=>cache.addAll(APP_FILES)).then(()=>self.skipWaiting())));
self.addEventListener('activate',event=>event.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(key=>key.startsWith('floatnote-notepad-web-') && key!==CACHE).map(key=>caches.delete(key)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',event=>{
 const req=event.request, url=new URL(req.url);
 if(req.method!=='GET'||url.origin!==location.origin)return;
 if(req.mode==='navigate'){
  event.respondWith(fetch(req).then(response=>{
   if(response.ok && (url.pathname===new URL('./',self.registration.scope).pathname||url.pathname===new URL('./index.html',self.registration.scope).pathname)){
    const copy=response.clone();event.waitUntil(caches.open(CACHE).then(cache=>cache.put(new URL('./index.html',self.registration.scope).href,copy)));
   }
   return response;
  }).catch(()=>caches.match(new URL('./index.html',self.registration.scope).href)));
  return;
 }
 if(APP_FILES.some(path=>new URL(path,self.registration.scope).pathname===url.pathname)){
  event.respondWith(caches.match(req).then(hit=>hit||fetch(req)));
 }
});
