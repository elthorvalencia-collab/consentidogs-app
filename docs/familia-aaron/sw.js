/* Aaron el Travieso: jugar sin internet */
var CACHE = "aaron-travieso-v23";
var ARCHIVOS = ["./", "./index.html", "./manifest.webmanifest", "./icon.svg", "./icon-192.png", "./icon-512.png", "./img-0.js", "./img-1.js", "./img-2.js", "./img-3.js", "./img-4.js", "./img-5.js", "./img-6.js", "./img-7.js", "./img-8.js", "./img-9.js", "./img-10.js", "./img-11.js", "./img-12.js", "./img-13.js", "./img-14.js", "./img-15.js", "./img-16.js", "./img-17.js", "./img-18.js", "./img-19.js", "./img-20.js", "./img-21.js", "./img-22.js", "./img-23.js", "./img-24.js", "./img-25.js", "./img-26.js", "./img-27.js", "./img-28.js", "./img-29.js", "./img-30.js", "./img-31.js", "./img-32.js", "./img-33.js", "./img-34.js", "./img-35.js", "./img-36.js", "./img-37.js", "./img-38.js", "./img-39.js", ];
self.addEventListener("install", function(e){
  e.waitUntil(caches.open(CACHE).then(function(c){
      return Promise.all(ARCHIVOS.map(function(a){ return c.add(a).catch(function(){}); }));
    })
    .then(function(){ return self.skipWaiting(); }));
});
self.addEventListener("activate", function(e){
  e.waitUntil(caches.keys().then(function(claves){
    return Promise.all(claves.filter(function(k){ return k !== CACHE; })
      .map(function(k){ return caches.delete(k); }));
  }).then(function(){ return self.clients.claim(); }));
});
self.addEventListener("fetch", function(e){
  if(e.request.method !== "GET") return;
  var url = new URL(e.request.url);
  if(url.origin !== self.location.origin) return; /* el servidor del torneo va en vivo */
  e.respondWith(caches.match(e.request, {ignoreSearch:true}).then(function(guardado){
    var red = fetch(e.request).then(function(resp){
      if(resp && resp.ok){
        var copia = resp.clone();
        caches.open(CACHE).then(function(c){ c.put(e.request, copia); });
      }
      return resp;
    }).catch(function(){ return guardado; });
    return guardado || red;
  }));
});
