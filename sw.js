self.addEventListener("install",e=>{e.waitUntil(caches.open("helpme-v1").then(c=>c.addAll(["./","./index.html","./manifest.json","./icon.png"])).then(()=>self.skipWaiting()))});
self.addEventListener("activate",e=>{e.waitUntil(self.clients.claim())});
self.addEventListener("fetch",e=>{if(e.request.method!=="GET")return;
 e.respondWith(fetch(e.request).then(r=>{const c=r.clone();caches.open("helpme-v1").then(x=>x.put(e.request,c));return r}).catch(()=>caches.match(e.request)))});
