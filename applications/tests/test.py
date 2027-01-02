from playwright.sync_api import sync_playwright
from pathlib import Path
import hashlib, http.server, threading, functools, os
class Handler(http.server.SimpleHTTPRequestHandler):
 def log_message(self,*a):pass
 def do_GET(self):
  if self.path.lower()=='/movienight/status':
   self.send_response(200);self.send_header('Content-type','application/json');self.end_headers();self.wfile.write(b'{"solo":true}')
  else:super().do_GET()
server=http.server.ThreadingHTTPServer(('127.0.0.1',0),functools.partial(Handler,directory='preview'))
threading.Thread(target=server.serve_forever,daemon=True).start()
site='http://127.0.0.1:'+str(server.server_port)
app=site+'/dragon-stream/applications/'
with sync_playwright() as pw:
 b=pw.chromium.launch(channel='chrome')
 page=b.new_page(viewport={'width':1366,'height':865})
 errors=[]
 page.on('pageerror',lambda e: errors.append(str(e)))
 page.on('console',lambda msg:print(msg.text[:160]) if msg.type=='error' else None)
 page.goto(site+'/web/#/login')
 page.wait_for_timeout(160)
 btn=page.locator('#dragon-applications-link')
 assert btn.count()==0
 page.evaluate("window.session=true;location.hash='/home'")
 btn.wait_for(timeout=4000)
 assert page.locator('[data-mn-dice]').count()==1
 page.add_script_tag(url=app+'bouton.js')
 assert btn.count()==1
 page.screenshot(path='head.png',clip={'x':1140,'y':0,'width':226,'height':68})
 page.evaluate('document.querySelector("header").innerHTML=\'<button aria-controls="app-user-menu">Y</button>\'')
 btn.wait_for(timeout=2000)
 assert btn.count()==1
 page.evaluate("window.session=false;location.hash='/login'")
 btn.wait_for(state='detached',timeout=2000)
 page.evaluate("document.querySelector('header').innerHTML='<div class=headerRight><button class=headerSearchButton>Search</button></div>';window.session=true;location.hash='/home'")
 btn.wait_for(timeout=2000)
 assert page.locator('.headerRight #dragon-applications-link').count()==1
 btn.click()
 page.wait_for_url(app,timeout=3000)
 page.evaluate('document.fonts.ready')
 page.screenshot(path='desktop.png',full_page=True)
 print('Header & auth OK')
 assert page.locator('article').count()==3
 assert page.locator('#origin').inner_text()==site
 for idx,id in enumerate(['tv','android','iphone']):
  card=page.locator('#'+id)
  url=card.locator('a').evaluate('el=>el.href')
  print(id,url)
  Path(id+'.url').write_text(url)
  card.locator('[data-qr]').click()
  page.locator('dialog[open] canvas').wait_for(timeout=2500)
  page.locator('canvas').screenshot(path=id+'-qr.png')
  assert page.locator('#target').evaluate('el=>el.href')==url
  page.keyboard.press('Escape')
  card.locator('.guide').click()
  assert page.locator('dialog[open] li').count()>=3
  page.locator('#dismiss').click()
  assert not page.locator('dialog').is_visible()
  if id=='android':
   assert url.endswith('/DragonStream-Mobile-0.2.0.apk')
   with page.expect_download() as ev:
    card.locator('a').click()
   assert hashlib.sha256(ev.value.path().read_bytes()).hexdigest()==Path('package/www/applications/SHA256SUMS.txt').read_text().split()[0]
  elif id=='iphone':
   assert url==site+'/dragon-stream/'
   assert 'Dragon Stream' in page.request.get(url).text()
 for w in [1200,1024,900,768,390,320]:
  page.set_viewport_size({'width':w,'height':844})
  assert page.evaluate('document.documentElement.scrollWidth<=innerWidth'),w
  if w==390:
   page.screenshot(path='mobile.png',full_page=True)
   page.locator('#iphone .guide').click()
   page.screenshot(path='guide.png')
   page.locator('#dismiss').click()
 page.locator('#return').click()
 page.wait_for_url('**/web/**',timeout=3000)
 print('Errors',errors)
 assert not errors
 b.close()
server.shutdown()
