"""Smoke-test the real Flutter web bundle on loopback with an in-memory Jellyfin fixture."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
from threading import Thread

from playwright.sync_api import sync_playwright

server = ThreadingHTTPServer(('127.0.0.1', 0), partial(SimpleHTTPRequestHandler, directory='www'))
Thread(target=server.serve_forever, daemon=True).start()
site = f'http://127.0.0.1:{server.server_port}'
mock = 'https://jellyfin.example.org'
config = json.loads(Path('www/config.json').read_text())
assert not config['forcedServerUrl'] and config['brandingName'] == 'Dragon Stream'
calls, errors = [], []
out = Path('screens')
out.mkdir(exist_ok=True)

def intercept(route):
    req = route.request
    url = req.url.split('?')[0]
    if url == site + '/config.json' and use_mock:
        return route.fulfill(json={**config, 'forcedServerUrl': mock})
    if url.startswith(site + '/'):
        return route.continue_()
    if not url.startswith(mock + '/'):
        return route.abort()
    path = url[len(mock):].lower()
    print(req.method, path)
    headers = {'Access-Control-Allow-Origin': site, 'Access-Control-Allow-Credentials':'true',
        'Access-Control-Allow-Headers':req.headers.get('access-control-request-headers','*'),
        'Access-Control-Allow-Methods':'GET,POST,OPTIONS'}
    if req.method == 'OPTIONS':
        return route.fulfill(status=204, headers=headers)
    calls.append(path)
    if 'system/info' in path:
        data = dict(ServerName='Cinéma démo', Version='10.11.8', ProductName='Jellyfin Server',
                    OperatingSystem='Linux', Id='a'*32, StartupWizardCompleted=True, LocalAddress=mock)
    elif 'users/public' in path:
        data = []
    elif 'quickconnect/enabled' in path:
        data = False
    elif 'system/ping' in path:
        data = 'Jellyfin Server'
    elif 'branding/configuration' in path:
        data = {}
    else:
        return route.fulfill(status=404, json={}, headers=headers)
    return route.fulfill(json=data, headers=headers)

with sync_playwright() as pw:
    browser = pw.chromium.launch(channel='chrome',args=['--enable-unsafe-swiftshader'])
    for use_mock in [False, True]:
        page = browser.new_page(viewport={'width':390,'height':844}, device_scale_factor=2,
              locale='fr-FR', has_touch=True, is_mobile=True, service_workers='block')
        page.on('pageerror', lambda e: errors.append(str(e)[:200]))
        page.route('**/*',intercept)
        page.goto(site, wait_until='domcontentloaded')
        try:
            page.locator('flutter-view').first.wait_for(state='attached',timeout=45000)
            page.wait_for_timeout(6000)
        finally:
            page.screenshot(path=out / ('login.png' if use_mock else 'servers.png'))
        print('Page', page.title(),page.url)
        assert page.title() == 'Dragon Stream'
        if use_mock:
            page.set_viewport_size({'width':844,'height':390})
            page.wait_for_timeout(1500)
            page.screenshot(path=out / 'landscape.png')
        page.close()
    browser.close()
server.shutdown()
print('Mock endpoints', calls, 'Uncaught exceptions',errors)
assert not errors
assert any('system/info' in x for x in calls)
assert any('users/public' in x for x in calls)
