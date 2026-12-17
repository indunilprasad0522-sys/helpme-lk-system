/* HELP ME LK: no-cache service worker — clears old caches and unregisters itself */
self.addEventListener("install",e=>{self.skipWaiting()});
self.addEventListener("activate",e=>{e.waitUntil((async()=>{
  const ks=await caches.keys();await Promise.all(ks.map(k=>caches.delete(k)));
  await self.registration.unregister();
  const cs=await self.clients.matchAll({type:"window"});
  cs.forEach(c=>c.navigate(c.url));
})())});
self.addEventListener("fetch",e=>{e.respondWith(fetch(e.request,{cache:"no-store"}))});
