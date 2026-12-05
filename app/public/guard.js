/* Central RMC: os módulos só funcionam com a Central aberta */
(function(){
  var p=location.pathname; if(/^\/(central|login|boot)\.html$/.test(p)) return;
  var box=null;
  function mostra(ligada){
    if(ligada){ if(box){box.remove();box=null} return }
    if(box) return;
    box=document.createElement('div'); box.id='central-bloq';
    box.style.cssText='position:fixed;inset:0;background:#fff;color:#0a2a5e;z-index:999999;display:flex;flex-direction:column;align-items:center;justify-content:center;font:18px "Segoe UI",Arial,sans-serif;text-align:center;padding:24px';
    box.innerHTML='<div style="font-size:26px;font-weight:800;color:#0b3f8f;margin-bottom:12px">Central RMC não está aberta</div><div>Abra a Central RMC para usar este módulo.</div><button style="margin-top:20px;padding:12px 22px;font:700 16px Segoe UI,Arial;background:#1c58b0;color:#fff;border:0;border-radius:6px;cursor:pointer" onclick="window.open(\'/central.html\',\'_blank\')">Abrir Central RMC</button>';
    document.body.appendChild(box);
  }
  function ver(){ fetch('/api/central/status').then(function(r){return r.json()}).then(function(j){mostra(!!j.ligada)}).catch(function(){mostra(false)}) }
  ver(); setInterval(ver,2000);
})();
