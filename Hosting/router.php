<?php
/**
 * ACF EDUHUB - Clean URL Router (Subfolder & Root Compatible)
 * Menyajikan halaman FRONTEND/html/*.html dengan URL bersih tanpa /FRONTEND/ dan .html.
 * Contoh: /acf/ -> index.html, /acf/admin -> admin.html, /acf/kabar -> kabar.html
 */

$page = strtolower(trim((string)($_GET['page'] ?? 'index')));
$page = preg_replace('/\.html$/i', '', $page);

if ($page === '' || $page === 'index') {
    $page = 'index';
}

if (!preg_match('/^[a-z0-9-]+$/', $page)) {
    http_response_code(404);
    header('Content-Type: text/html; charset=UTF-8');
    echo '<!DOCTYPE html><html lang="id"><head><meta charset="UTF-8"><title>404 - Halaman Tidak Ditemukan</title></head><body style="font-family:sans-serif;text-align:center;padding:60px 20px;"><h1>404</h1><p>Halaman tidak ditemukan.</p></body></html>';
    exit;
}

$htmlDir  = __DIR__ . '/FRONTEND/html';
$htmlPath = $htmlDir . '/' . $page . '.html';

if (!is_file($htmlPath)) {
    http_response_code(404);
    header('Content-Type: text/html; charset=UTF-8');
    echo '<!DOCTYPE html><html lang="id"><head><meta charset="UTF-8"><title>404 - Halaman Tidak Ditemukan</title></head><body style="font-family:sans-serif;text-align:center;padding:60px 20px;"><h1>404</h1><p>Halaman tidak ditemukan.</p></body></html>';
    exit;
}

header('Content-Type: text/html; charset=UTF-8');
if ($page === 'admin') {
    header('X-Robots-Tag: noindex, nofollow, noarchive');
}

// Hitung base path otomatis (contoh: '/acf' di registermember.xyz/acf, '' di root domain)
$scriptDir = str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? '/'));
$base      = ($scriptDir === '/' || $scriptDir === '.' || $scriptDir === '') ? '' : rtrim($scriptDir, '/');
$frontBase = $base . '/FRONTEND';

// Kumpulkan daftar slug halaman valid agar hanya tautan internal yang di-rewrite
$validPages = [];
foreach (glob($htmlDir . '/*.html') ?: [] as $f) {
    $validPages[strtolower(basename($f, '.html'))] = true;
}

$html = file_get_contents($htmlPath);
if ($html === false) {
    http_response_code(500);
    echo 'Gagal membaca halaman.';
    exit;
}

// 1. Rewrite atribut aset relatif (../css/, ../js/, ../assets/) ke <base>/FRONTEND/...
$html = preg_replace(
    '/\b(src|href|poster|data-[a-z0-9_-]+)=(["\'])\.\.\/(css|js|assets)\//i',
    '$1=$2' . $frontBase . '/$3/',
    $html
);

// 2. Rewrite inline CSS url('../assets/...')
$html = preg_replace(
    '/url\(\s*(["\']?)\.\.\/(css|js|assets)\//i',
    'url($1' . $frontBase . '/$2/',
    $html
);

// 3. Rewrite tautan halaman internal (*.html -> clean URL tanpa .html)
$html = preg_replace_callback(
    '/\bhref=(["\'])([a-z0-9-]+)\.html(\?[^"\'#]*)?(#[^"\']*)?\1/i',
    static function ($m) use ($validPages, $base) {
        $quote = $m[1];
        $slug  = strtolower($m[2]);
        $query = $m[3] ?? '';
        $hash  = $m[4] ?? '';
        if (!isset($validPages[$slug])) {
            return $m[0];
        }
        $target = ($slug === 'index') ? ($base . '/') : ($base . '/' . $slug);
        return 'href=' . $quote . $target . $query . $hash . $quote;
    },
    $html
);

// 4. Inject runtime URL shim di awal <head> untuk aset & tautan yang dirender dinamis oleh JS
$baseJson = json_encode($base, JSON_UNESCAPED_SLASHES);
$pageJson = json_encode($page, JSON_UNESCAPED_SLASHES);

$shim = <<<HTML
<script data-acf-router="1">
(function(){
  var B={$baseJson},F=B+"/FRONTEND";
  window.ACF_BASE_PATH=B;
  window.ACF_FRONTEND_PATH=F;
  window.ACF_CURRENT_PAGE={$pageJson};
  window.ACF_CUSTOM_API_URL=location.origin+B+"/BACKEND/api";
  function fixUrl(u){
    if(typeof u!=="string")return u;
    var t=u.trim();
    if(t.indexOf("../assets/")===0)return F+"/assets/"+t.slice(10);
    if(t.indexOf("../css/")===0)return F+"/css/"+t.slice(7);
    if(t.indexOf("../js/")===0)return F+"/js/"+t.slice(6);
    if(t.indexOf("../../BACKEND/")===0)return B+"/BACKEND/"+t.slice(14);
    if(t.indexOf("../BACKEND/")===0)return B+"/BACKEND/"+t.slice(11);
    if(B&&t.indexOf(location.origin+"/assets/")===0)return location.origin+F+"/assets/"+t.slice((location.origin+"/assets/").length);
    if(B&&t.indexOf("/assets/")===0)return F+"/assets/"+t.slice(8);
    if(/^[a-z0-9-]+\.html([?#].*)?$/i.test(t)){
      var m=t.match(/^([a-z0-9-]+)\.html([?#].*)?$/i);
      if(m){var s=m[1].toLowerCase(),q=m[2]||"";return (s==="index"?(B+"/"):(B+"/"+s))+q;}
    }
    return u;
  }
  window.ACF_RESOLVE_URL=fixUrl;
  var origSetAttr=Element.prototype.setAttribute;
  Element.prototype.setAttribute=function(n,v){
    if(typeof n==="string"&&/^(src|href|poster|data-[a-z0-9_-]+)$/i.test(n)&&typeof v==="string"){v=fixUrl(v);}
    return origSetAttr.call(this,n,v);
  };
  [["HTMLImageElement","src"],["HTMLScriptElement","src"],["HTMLLinkElement","href"],["HTMLAnchorElement","href"],["HTMLIFrameElement","src"]].forEach(function(p){
    var C=window[p[0]];if(!C)return;
    var d=Object.getOwnPropertyDescriptor(C.prototype,p[1]);
    if(d&&d.set){
      Object.defineProperty(C.prototype,p[1],{
        configurable:true,enumerable:true,get:d.get,
        set:function(v){return d.set.call(this,typeof v==="string"?fixUrl(v):v);}
      });
    }
  });
  if(window.fetch){
    var origFetch=window.fetch;
    window.fetch=function(i,o){
      if(typeof i==="string"){i=fixUrl(i);}
      return origFetch.call(this,i,o);
    };
  }
  if(window.XMLHttpRequest){
    var origOpen=XMLHttpRequest.prototype.open;
    XMLHttpRequest.prototype.open=function(m,u){
      if(typeof u==="string"){arguments[1]=fixUrl(u);}
      return origOpen.apply(this,arguments);
    };
  }
  if(window.open){
    var origWinOpen=window.open;
    window.open=function(u){
      if(typeof u==="string"){arguments[0]=fixUrl(u);}
      return origWinOpen.apply(this,arguments);
    };
  }
  function patchNode(n){
    if(!n||n.nodeType!==1)return;
    ["src","href","poster","data-src","data-pdf"].forEach(function(a){
      var v=n.getAttribute&&n.getAttribute(a);
      if(v){var fv=fixUrl(v);if(fv!==v)origSetAttr.call(n,a,fv);}
    });
    var st=n.getAttribute&&n.getAttribute("style");
    if(st&&st.indexOf("../assets/")!==-1){
      origSetAttr.call(n,"style",st.replace(/\.\.\/assets\//g,F+"/assets/"));
    }
    if(n.querySelectorAll){
      n.querySelectorAll('[src^="../"],[href^="../"],[href$=".html"],[href*=".html?"],[href*=".html#"],[style*="../assets/"]').forEach(patchNode);
    }
  }
  var mo=new MutationObserver(function(ms){
    for(var i=0;i<ms.length;i++){
      var ns=ms[i].addedNodes;
      for(var j=0;j<ns.length;j++)patchNode(ns[j]);
    }
  });
  mo.observe(document.documentElement,{childList:true,subtree:true});
})();
</script>
HTML;

$injected = preg_replace('/<head(\s[^>]*)?>/i', '$0' . "\n" . $shim, $html, 1);
echo $injected !== null ? $injected : $html;
