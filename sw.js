/* HELP ME LK service worker v20261217ac — network-first so updates show immediately, cache only as offline fallback */
const CACHE='helpme-v20261217ac';
self.addEventListener('install',e=>{self.skipWaiting();e.waitUntil(caches.open(CACHE).then(c=>c.addAll(['./icon-192.png','./icon-512.png','./icon-maskable-512.png','./apple-touch-icon.png','./manifest.json'])).catch(()=>{}))});
self.addEventListener('activate',e=>{e.waitUntil((async()=>{const ks=await caches.keys();await Promise.all(ks.filter(k=>k!==CACHE).map(k=>caches.delete(k)));await self.clients.claim()})())});
self.addEventListener('fetch',e=>{
  const u=new URL(e.request.url);
  if(e.request.method!=='GET'||u.origin!==location.origin)return;
  e.respondWith((async()=>{
    try{const r=await fetch(e.request);if(r&&r.ok){const c=await caches.open(CACHE);c.put(e.request,r.clone())}return r}
    catch(_){const hit=await caches.match(e.request,{ignoreSearch:true});if(hit)return hit;if(e.request.mode==='navigate'){const shell=await caches.match('./index.html',{ignoreSearch:true});if(shell)return shell}throw _}
  })());
});
