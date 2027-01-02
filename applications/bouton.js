/* [Dragon] Applications 0.1.0 | JavaScript Injector */
(() => {
  'use strict';
  const key = '__dragonApplicationsButton';
  if (window[key]) { window[key].refresh(); return; }
  const id = 'dragon-applications-link';
  const path = '/dragon-stream/applications/';
  const button = document.createElement('a');
  button.id = id;
  button.href = path;
  button.title = 'Applications Dragon Stream';
  button.setAttribute('aria-label', button.title);
  button.setAttribute('referrerpolicy','no-referrer');
  button.style.cssText = 'display:inline-flex;align-items:center;justify-content:center;flex:0 0 auto;cursor:pointer;color:inherit;width:40px;height:40px;box-sizing:border-box;padding:8px;vertical-align:middle;border:0;border-radius:50%;text-decoration:none';
  const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  for (const [k,v] of Object.entries({viewBox:'0 0 24 24',width:'24',height:'24',fill:'none',stroke:'currentColor','stroke-width':'1.8','stroke-linejoin':'round','stroke-linecap':'round','aria-hidden':'true'})) svg.setAttribute(k,v);
  const line = document.createElementNS(svg.namespaceURI,'path');
  line.setAttribute('d','M19 6.5V5a1 1 0 0 0-1-1H3a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h9m-3 0v3m-3 0h6M16 9h5a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1h-5a1 1 0 0 1-1-1V10a1 1 0 0 1 1-1Zm2.25 9.5h.5');
  svg.append(line);
  button.append(svg);
  function paint() {
    const active = button.matches(':hover,:focus-visible');
    button.style.backgroundColor = active ? 'rgba(95,222,204,.14)' : 'transparent';
    button.style.color = active ? '#69dfcc' : 'inherit';
  }
  for(const name of ['mouseenter','mouseleave','focus','blur']) button.addEventListener(name,paint);
  let frame=0;
  function refresh() {
    if (!frame) frame=requestAnimationFrame(sync);
  }
  function sync() {
    frame=0;
    let connected=false;
    try { connected=!!window.ApiClient?.accessToken?.(); } catch {}
    if (!connected || /(?:^#\/?)(?:login|selectserver|startup|wizard)(?:[/?]|$)/i.test(location.hash)) {
      button.remove(); return;
    }
    const first = s => [...document.querySelectorAll(s)].find(x=>x.getClientRects().length);
    const anchor = first('a.MuiIconButton-root[href="#/search"],.headerRight .headerSearchButton,header a[href="#/search"],[role="banner"] a[href="#/search"]')
      || first('[data-testid="SearchIcon"]')?.closest('header button,header a,.MuiIconButton-root')
      || first('button[aria-controls="app-user-menu"],.headerRight .btnCast') || first('a[href="#/search"]');
    const host=anchor?.parentElement || first('.headerRight');
    if (!host) {button.remove();return;}
    if(button.parentElement===host) return;
    button.className=anchor?.classList.contains('MuiIconButton-root')
      ? 'MuiButtonBase-root MuiIconButton-root' : 'headerButton paper-icon-button-light';
    if(anchor) anchor.before(button); else host.prepend(button);
  }
  const observer=new MutationObserver(refresh);
  observer.observe(document.documentElement,{childList:true,subtree:true});
  window.addEventListener('hashchange',refresh);
  window.addEventListener('pageshow',refresh);
  document.addEventListener('visibilitychange',refresh);
  const timer=setInterval(()=>{if(!document.hidden)refresh();},3000);
  window[key]={refresh,dispose(){
    observer.disconnect(); clearInterval(timer); cancelAnimationFrame(frame);
    window.removeEventListener('hashchange',refresh);
    window.removeEventListener('pageshow',refresh);
    document.removeEventListener('visibilitychange',refresh);
    button.remove(); delete window[key];
  }};
  refresh();
})();
