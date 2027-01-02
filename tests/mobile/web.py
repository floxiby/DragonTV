"""Smoke-test the real Flutter web bundle on loopback with an in-memory Jellyfin fixture."""
import os
import json
from pathlib import Path
from playwright.sync_api import sync_playwright
from urllib.request import urlopen

engine = os.environ.get('BROWSER', 'chrome')
origin = 'http://127.0.0.1:8181'
site = origin + '/dragon-stream/'
with urlopen(site+'manifest.json') as req:
    manifest = json.load(req)
    assert manifest['scope'] == './' and manifest['start_url']=='./'
    assert manifest['display']=='standalone' and manifest['name']=='Dragon Stream'
with urlopen(origin+'/System/Info/Public') as req:
    assert req.read() == b'fixture'
with urlopen(site+'main.dart.wasm') as req:
    assert req.headers.get_content_type() == 'application/wasm'
    assert req.read(4) == bytes([0,97,115,109])
mock = origin
config = json.loads(Path('www/config.json').read_text())
assert not config['forcedServerUrl'] and config['brandingName'] == 'Dragon Stream'
calls, errors, pins, listed = [], [], [], []
approve = False
household = dict(Id='b'*32, Name='AA_XX', ServerId='a'*32, Policy={'IsAdministrator':False})
guest = dict(household, Id='c'*32, Name='AA_YY')
out = Path('screens') / engine
out.mkdir(exist_ok=True,parents=True)

def intercept(route):
    req = route.request
    url = req.url.split('?')[0]
    if url == site + 'config.json' and use_mock:
        return route.fulfill(json={**config, 'forcedServerUrl': mock})
    if url.startswith(site):
        return route.continue_()
    if not url.startswith(mock + '/'):
        return route.abort()
    path = url[len(mock):].lower()
    print(req.method, path)
    headers = {'Access-Control-Allow-Origin': origin, 'Access-Control-Allow-Credentials':'true',
        'Access-Control-Allow-Headers':req.headers.get('access-control-request-headers','*'),
        'Access-Control-Allow-Methods':'GET,POST,OPTIONS'}
    if req.method == 'OPTIONS':
        return route.fulfill(status=204, headers=headers)
    calls.append(path)
    if path == '/system/info/public':
        data = dict(ServerName='Cinéma démo', Version='10.11.8', ProductName='Jellyfin Server',
                    OperatingSystem='Linux', Id='a'*32, StartupWizardCompleted=True, LocalAddress=mock)
    elif 'users/public' in path:
        data = []
    elif 'quickconnect/enabled' in path:
        data = True
    elif path in ('/quickconnect/initiate', '/quickconnect/connect'):
        data = dict(Code='123456', Secret='simulated-session', Authenticated=approve and path.endswith('/connect'))
    elif path == '/users/authenticatewithquickconnect':
        data = dict(User=household, ServerId='a'*32, AccessToken='simulated-token')
    elif path == '/plugins/profiles/info':
        data = dict(Disabled=False, ApiVersion=2)
    elif path == '/plugins/profiles/list':
        auth = req.headers.get('authorization','')
        expected = ('simulated-token','profile-session','alex-session')
        listed.append(len(listed) < len(expected) and expected[len(listed)] in auth)
        data = [dict(ProfileUserId=household['Id'], ProfileName='Alex', RequiresPin=False),
                dict(ProfileUserId=guest['Id'], ProfileName='Camille', RequiresPin=True)]
    elif path == '/plugins/profiles/switch':
        payload = req.post_data_json
        selected = payload['profileId'].replace('-','')
        assert not payload['endPreviousSession']
        if selected == household['Id']:
            assert 'pin' not in payload and 'profile-session' in req.headers.get('authorization','')
            return route.fulfill(json=dict(JellyfinUserId=selected, ActiveProfileToken='alex-session'),headers=headers)
        assert selected == guest['Id']
        pins.append(payload.get('pin'))
        if pins[-1] != '1234':
            return route.fulfill(status=403,json={},headers=headers)
        data = dict(JellyfinUserId=guest['Id'], ActiveProfileToken='profile-session')
    elif path in ('/users/me', '/users/'+guest['Id'], '/users/'+household['Id']):
        data = guest if 'profile-session' in str(req.headers) else household
    elif path == '/sessions/logout':
        return route.fulfill(status=204, headers=headers)
    elif path == '/userviews' or path.endswith('/views') or '/items' in path:
        data = dict(Items=[], TotalRecordCount=0)
    elif 'system/ping' in path:
        data = 'Jellyfin Server'
    elif 'branding/configuration' in path:
        data = {}
    else:
        return route.fulfill(status=404, json={}, headers=headers)
    return route.fulfill(json=data, headers=headers)

with sync_playwright() as pw:
    if engine == 'webkit':
        browser = pw.webkit.launch()
        ua = pw.devices['iPhone 13']['user_agent']
    else:
        browser = pw.chromium.launch(channel='chrome',args=['--enable-unsafe-swiftshader'])
        ua = pw.devices['Pixel 5']['user_agent']
    for use_mock in [False, True]:
        page = browser.new_page(viewport={'width':390,'height':844}, device_scale_factor=2,
              locale='fr-FR', user_agent=ua, has_touch=True, is_mobile=True, service_workers='allow')
        page.on('pageerror', lambda e: errors.append(str(e)[:200]))
        page.on('requestfailed',lambda request:print('Request failed',request.method,request.url.split('?')[0],request.failure))
        page.route('**/*',intercept)
        page.goto(site, wait_until='domcontentloaded')
        try:
            page.locator('flutter-view').first.wait_for(state='attached',timeout=45000)
            page.wait_for_timeout(7500)
        finally:
            page.screenshot(path=out / ('saved.png' if use_mock else 'servers.png'))
        print('Page', page.title(),page.url)
        assert page.title() == 'Dragon Stream'
        assert page.evaluate('document.baseURI') == site
        if engine == 'chrome':
            page.wait_for_function('navigator.serviceWorker.controller != null',timeout=12000)
            assert page.evaluate('navigator.serviceWorker.ready.then(r=>r.scope)') == site
        if not use_mock:
            page.touchscreen.tap(155,350)
            page.wait_for_timeout(800)
            page.keyboard.insert_text(mock)
            page.wait_for_timeout(500)
            page.screenshot(path=out / 'address.png')
            page.keyboard.press('Enter')
            page.wait_for_timeout(2200)
            page.screenshot(path=out / 'found.png')
            assert '/system/info/public' in calls, calls
            page.touchscreen.tap(178,500)
            page.wait_for_timeout(2500)
            assert '/login?' in page.url, page.url
            assert '/quickconnect/initiate' in calls, calls
            quick_panel = page.screenshot(path=out / 'quick.png')
            page.touchscreen.tap(264,276)
            page.wait_for_timeout(1000)
            password_panel = page.screenshot(path=out / 'password.png')
            assert page.locator('input,textarea').count() > 0 and password_panel != quick_panel, 'Login tab did not switch'
            calls.clear()
        if use_mock:
            # The configured server is saved first. The user chooses its tile.
            page.touchscreen.tap(156,257)
            page.wait_for_timeout(3000)
            page.screenshot(path=out / 'login.png')
            print('Login screen', page.url)
            assert '/login?' in page.url
            assert '/quickconnect/initiate' in calls, calls
            page.set_viewport_size({'width':844,'height':390})
            page.wait_for_timeout(1500)
            page.screenshot(path=out / 'landscape.png')
            page.set_viewport_size({'width':390,'height':844})
            approve = True
            for _ in range(30):
                page.wait_for_timeout(500)
                if listed:
                    break
            page.wait_for_timeout(1500)
            page.screenshot(path=out / 'profiles.png')
            assert listed == [True], calls
            page.touchscreen.tap(262,460)
            page.wait_for_timeout(1000)
            page.screenshot(path=out / 'pin.png')
            for code in ('9999', '1234'):
                if pins:
                    page.touchscreen.tap(195,485)
                page.keyboard.type(code,delay=100)
                page.keyboard.press('Enter')
                page.wait_for_timeout(1800)
                page.screenshot(path=out / ('refused.png' if code=='9999' else 'confirmed.png'))
                assert pins and pins[-1] == code, pins
                if code=='9999':
                    assert '/sessions/logout' not in calls
            assert '/users/me' in calls and '/sessions/logout' in calls, calls
            approve = False
            page.wait_for_timeout(7500)
            print('After sign in',page.url,'errors',errors)
            page.screenshot(path=out / 'home.png')
            if '/setup' in page.url:
                page.touchscreen.tap(290,20)
                page.wait_for_timeout(4500)
            page.screenshot(path=out / 'library.png')
            print('Library',page.url)
            page.locator('flt-semantics-placeholder').first.evaluate('(node) => node.click()',timeout=5000)
            page.wait_for_timeout(1500)
            you = page.locator('[aria-label="Vous"]').first
            if not you.count():
                you = page.get_by_text('Vous', exact=True).first
            if you.count():
                you.evaluate('(el) => el.click()')
            else:
                page.touchscreen.tap(328,796)
            page.wait_for_timeout(1500)
            page.screenshot(path=out / 'account.png')
            page.wait_for_timeout(1200)
            switch = page.get_by_text('Changer de profil', exact=False).first
            if switch.count()==0:
                switch = page.locator('[aria-label*="Changer de profil"]').first
            print('Switch profile button',switch.count())
            assert switch.count(), 'Action Changer de profil introuvable'
            switch.evaluate('(el) => el.click()')
            page.wait_for_timeout(2000)
            page.screenshot(path=out / 'switch.png')
            assert listed == [True,True],listed
            page.touchscreen.tap(125,460)
            page.wait_for_timeout(8000)
            page.screenshot(path=out / 'unlocked.png')
            assert calls.count('/plugins/profiles/switch') == 3 and calls.count('/sessions/logout') == 2, calls
            page.goto(site, wait_until='domcontentloaded')
            page.wait_for_timeout(7500)
            page.screenshot(path=out / 'restart.png')
            print('Restart',page.url,listed, errors)
            assert listed == [True, True, True], calls
        page.close()
    browser.close()

print('Mock endpoints', calls, 'Uncaught exceptions',errors)
assert not errors
assert any('system/info' in x for x in calls)
assert any('users/public' in x for x in calls)
