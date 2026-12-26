// Keeps only the small start files of this page; the big game files are kept by the page itself. The folder v2/ is left alone.
const N="souvenirs-main-page",F=["./","index.html","index.js","index.audio.worklet.js","index.audio.position.worklet.js","cover.jpg","icon.png","manifest.webmanifest"];
self.addEventListener("install",e=>{self.skipWaiting();e.waitUntil(caches.open(N).then(c=>c.addAll(F)).catch(()=>{}))});
self.addEventListener("activate",e=>e.waitUntil(self.clients.claim()));
self.addEventListener("fetch",e=>{const u=new URL(e.request.url),b=new URL("./",self.registration.scope).pathname,p=u.pathname.slice(b.length);
 if(e.request.method!=="GET"||u.origin!==location.origin||!u.pathname.startsWith(b)||p.includes("/")||/part|wasm/.test(p))return;
 e.respondWith(fetch(e.request).then(r=>{if(r.ok){const c=r.clone();caches.open(N).then(x=>x.put(e.request,c)).catch(()=>{})}return r}).catch(()=>caches.match(e.request,{ignoreSearch:true})))});
