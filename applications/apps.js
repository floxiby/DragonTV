(() => {
  'use strict';
  const $ = sel => document.querySelector(sel);
  const modal = $('dialog');
  const contents = $('#body');
  const address = location.origin;
  const server = $('#origin');
  const opener = $('#target');
  const back = $('#return');
  const from = document.referrer && new URL(document.referrer);
  if (from && from.origin === address && from.pathname.includes('/web/')) {
    back.addEventListener('click', event => {
      if (history.length > 1 && !event.ctrlKey && !event.metaKey) {
        event.preventDefault();
        history.back();
      }
    });
  }
  if (/^https?:$/.test(location.protocol)) {
    $('.host').hidden = false;
    server.textContent = address;
  }
  let timer;
  $('#copyAddress').addEventListener('click', async () => {
    const label = $('#copyAddress span');
    try {
      await navigator.clipboard.writeText(address);
      label.textContent = 'Copié';
    } catch {
      const selection=getSelection();
      selection.selectAllChildren(server);
      label.textContent = 'Sélectionné';
    }
    clearTimeout(timer);
    timer=setTimeout(()=>{label.textContent='Copier';},2500);
  });
  const instructions = {
    tv:'Scanne ce code pour télécharger l’APK TV sur ton téléphone, puis transfère-le sur la TV.',
    android:'Scanne ce code avec ton téléphone Android pour télécharger directement l’APK.',
    iphone:'Scanne ce code avec l’appareil photo de ton iPhone, puis ouvre le lien dans Safari.'
  };
  for (const card of document.querySelectorAll('article')) {
    const link=card.querySelector('.primary');
    const name=card.querySelector('h2').textContent;
    function open(isQr) {
      contents.replaceChildren();
      $('#modalTitle').textContent=(isQr?'QR code · ':'Installer sur ')+name;
      if(isQr) {
        const canvas=document.createElement('canvas');
        const text=document.createElement('p');
        canvas.setAttribute('role','img');
        canvas.setAttribute('aria-label','QR code pour '+name);
        text.textContent=instructions[card.id];
        try { window.dragonQr(link.href,canvas); contents.append(canvas); }
        catch { text.textContent='Le QR code est indisponible. Utilise le bouton ci-dessous.'; }
        contents.append(text);
      } else {
        contents.append(card.querySelector('template').content.cloneNode(true));
      }
      opener.href=link.href;
      opener.toggleAttribute('download',link.hasAttribute('download'));
      opener.replaceChildren(...Array.from(link.childNodes,n=>n.cloneNode(true)));
      modal.showModal();
      modal.scrollTop=0;
    }
    card.querySelector('[data-qr]').addEventListener('click',()=>open(true));
    card.querySelector('.guide').addEventListener('click',()=>open(false));
  }
  $('#dismiss').onclick=()=>modal.close();
  modal.addEventListener('click',e=>{
    if(e.target!==modal)return;
    const rect=modal.getBoundingClientRect();
    if(e.clientX<rect.left||e.clientX>rect.right||e.clientY<rect.top||e.clientY>rect.bottom)modal.close();
  });
})();
