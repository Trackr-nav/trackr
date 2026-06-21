/* Trackr prototype — router, theme, navigation, interactions */
(function () {
  const UI = window.UI;
  const APP = window.APP = { theme: 'dark', screen: null, params: {} };

  const INDEX = [
    ['Onboarding & auth', [['splash','Splash'],['onboard','The pitch'],['search','Public lookup'],['signin','Sign in'],['register','Register'],['verify_email','Verify email'],['forgot','Forgot password'],['verify','Enter code'],['reset','New password'],['reset_done','Reset done']]],
    ['The app', [['fleet','My Fleet'],['vehicle','Vehicle detail'],['map','Live map'],['asearch','Search'],['stats','Analytics'],['profile','Profile'],['paywall','Premium']]],
    ['Tracker (premium)', [['locate','Locate now'],['geofence','Geofences'],['geofence_edit','Create geofence'],['trips','Trip history'],['trip','Trip detail'],['killswitch','Engine kill switch'],['speedlimit','Speed alerts'],['share_loc','Share location'],['health','Health']]],
    ['Flare Network', [['alerts','Network hub'],['report','Report stolen'],['broadcast','Broadcasting'],['incoming','Incoming alert'],['sighting','Confirm sighting'],['sighting_done','Sighting sent'],['recovered','Recovered']]],
    ['Settings', [['settings','Settings hub'],['set_account','Account'],['set_billing','Subscription'],['set_devices','My devices'],['set_notif','Notifications'],['set_privacy','Privacy & data'],['set_security','Security'],['set_appearance','Appearance'],['set_help','Help & legal']]],
  ];

  function buildIndex() {
    const el = document.getElementById('index');
    el.innerHTML = INDEX.map(g => `
      <div class="idx-group">
        <div class="idx-h">${g[0]}</div>
        ${g[1].map(s => `<button class="idx-item" data-nav="${s[0]}"><span class="idx-dot"></span>${s[1]}</button>`).join('')}
      </div>`).join('');
  }

  function updateIndex(id) {
    document.querySelectorAll('.idx-item').forEach(b => b.classList.toggle('on', b.getAttribute('data-nav') === id));
  }

  function render(id, params) {
    const def = window.SCREENS[id];
    if (!def) return;
    APP.screen = id; APP.params = params || {};
    const res = def(APP.params);
    const lockDark = /data-theme-lock="dark"/.test(res.html);
    const theme = lockDark ? 'dark' : APP.theme;
    const ps = document.getElementById('phoneScreen');
    ps.setAttribute('data-theme', theme);
    ps.classList.toggle('has-tabs', !!res.tab);
    ps.innerHTML = UI.statusbar()
      + `<div class="screen-host">${res.html}</div>`
      + (res.tab ? UI.tabbar(res.tab) : '');
    updateIndex(id);
    enhance(ps);
    try { localStorage.setItem('trackr_screen', id); } catch (e) {}
  }
  window.go = render;

  function setTheme(t) {
    APP.theme = t;
    document.querySelectorAll('.theme-seg button').forEach(b => b.classList.toggle('on', b.dataset.theme === t));
    if (APP.screen) render(APP.screen, APP.params);
  }
  window.setAppTheme = setTheme;

  /* ---------- click interactions ---------- */
  document.addEventListener('click', (e) => {
    // toggle switch
    const tg = e.target.closest('[data-toggle]');
    if (tg) { e.stopPropagation(); tg.classList.toggle('on'); return; }

    // segmented control
    const segBtn = e.target.closest('.screen-host .seg button');
    if (segBtn) { segBtn.parentElement.querySelectorAll('button').forEach(b=>b.classList.remove('on')); segBtn.classList.add('on'); return; }

    // filter chips
    const chip = e.target.closest('.chips .chip');
    if (chip) { chip.parentElement.querySelectorAll('.chip').forEach(b=>b.classList.remove('on')); chip.classList.add('on'); return; }

    // direction / kind selectors
    const pick = e.target.closest('.dir, .kind-opt');
    if (pick) { pick.parentElement.querySelectorAll(pick.classList.contains('dir')?'.dir':'.kind-opt').forEach(b=>b.classList.remove('on')); pick.classList.add('on'); return; }

    // theme picker (appearance settings)
    const setth = e.target.closest('[data-set-theme]');
    if (setth) { setTheme(setth.getAttribute('data-set-theme')); return; }

    // map zoom
    const zoom = e.target.closest('[data-zoom]');
    if (zoom) {
      const w = document.getElementById('pmapWorld'); if (!w) return;
      let s = parseFloat(w.dataset.scale || '1');
      s = zoom.getAttribute('data-zoom') === 'in' ? Math.min(2.2, s + 0.3) : Math.max(1, s - 0.3);
      w.dataset.scale = s; w.style.transform = `scale(${s})`;
      return;
    }
    // locate me / locate a vehicle (visual recenter)
    const loc = e.target.closest('#locateMe, [data-locate]');
    if (loc) {
      const btn = document.getElementById('locateMe');
      if (btn) { btn.classList.add('pinging'); setTimeout(()=>btn.classList.remove('pinging'), 2000); }
      const vid = loc.getAttribute('data-locate');
      if (vid) {
        const w = document.getElementById('pmapWorld');
        if (w) { const v = window.DATA.vehicles.find(x=>x.id===vid); if (v){ const dx=(50-v.mapX)/100*340, dy=(46-v.mapY)/100*620; w.dataset.scale='1.5'; w.style.transform=`translate(${dx}px,${dy}px) scale(1.5)`; } }
        const tag = loc.closest('.pmap-veh'); if (tag) { tag.style.zIndex=20; }
      }
      // if it's a sheet "Locate" we don't navigate away
      if (loc.classList.contains('vrow-btn') || loc.id === 'locateMe' || loc.closest('.pmap-veh')) return;
    }

    // replay play (visual)
    const rp = e.target.closest('.replay-play');
    if (rp) { rp.innerHTML = rp.dataset.playing ? window.ic('play',20) : '<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor"><rect x="7" y="6" width="3.5" height="12" rx="1"/><rect x="13.5" y="6" width="3.5" height="12" rx="1"/></svg>'; rp.dataset.playing = rp.dataset.playing ? '' : '1'; return; }

    // copy link (visual feedback)
    const cp = e.target.closest('#copyLink, .share-link .cp');
    if (cp) { const o = cp.innerHTML; cp.innerHTML = window.ic('check',15) + ' Copied'; setTimeout(()=>cp.innerHTML = o, 1400); return; }

    // password eye
    const eye = e.target.closest('.field-eye');
    if (eye) { const inp = eye.parentElement.querySelector('input'); if (inp) inp.type = inp.type === 'password' ? 'text' : 'password'; return; }

    // navigation
    const nav = e.target.closest('[data-nav]');
    if (nav) {
      const id = nav.getAttribute('data-nav');
      if (window.SCREENS[id]) {
        const vid = nav.getAttribute('data-id');
        render(id, vid ? { id: vid } : {});
      }
      return;
    }
    const th = e.target.closest('.theme-seg button');
    if (th) { setTheme(th.dataset.theme); return; }
  });

  /* range sliders update labels live */
  document.addEventListener('input', (e) => {
    const r = e.target;
    if (r.matches && r.matches('input[type=range]')) {
      if (r.dataset.miLabel) { const l = document.getElementById(r.dataset.miLabel); if (l) l.innerHTML = r.value + '<small> mi</small>'; }
      if (r.dataset.speedLabel) { const l = document.getElementById(r.dataset.speedLabel); if (l) l.textContent = r.value; }
      if (r.dataset.radiusLabel) { const l = document.getElementById(r.dataset.radiusLabel); if (l) l.innerHTML = r.value + '<small> m</small>'; }
      if (r.dataset.radiusTarget) { const c = document.getElementById(r.dataset.radiusTarget); if (c) { const px = 70 + (r.value-100)/900*120; c.style.width = px+'px'; c.style.height = px+'px'; } }
    }
  });

  /* ---------- per-render enhancers ---------- */
  function enhance(root) {
    // slide-to-confirm (kill switch)
    root.querySelectorAll('[data-slide]').forEach(slide => {
      const thumb = slide.querySelector('.slide-thumb');
      const fill = slide.querySelector('.slide-fill');
      const label = slide.querySelector('.slide-label');
      if (!thumb) return;
      let dragging = false, startX = 0, x = 0;
      const max = () => slide.clientWidth - thumb.clientWidth - 10;
      const set = (px) => { x = Math.max(0, Math.min(max(), px)); thumb.style.left = (5 + x) + 'px'; fill.style.width = (thumb.clientWidth + x) + 'px'; };
      const done = () => {
        const action = slide.getAttribute('data-action');
        slide.classList.add('armed'); label.textContent = 'Confirm with PIN…';
        window.__ksAction = action;
        const ctl = document.getElementById('ksControl'), pin = document.getElementById('ksPin');
        setTimeout(() => { if (ctl && pin) { ctl.style.display='none'; pin.style.display='block'; const t=document.getElementById('ksPinTitle'); if(t) t.textContent = action==='running'?'Enter PIN to restore':'Enter PIN to immobilize'; } }, 350);
      };
      const onMove = (ev) => { if (!dragging) return; const cx = (ev.touches?ev.touches[0].clientX:ev.clientX); set(cx - startX); };
      const onUp = () => { if (!dragging) return; dragging = false; if (x >= max() - 4) done(); else set(0); document.removeEventListener('pointermove', onMove); document.removeEventListener('pointerup', onUp); };
      thumb.addEventListener('pointerdown', (ev) => { dragging = true; startX = (ev.clientX) - x; document.addEventListener('pointermove', onMove); document.addEventListener('pointerup', onUp); });
    });

    // PIN pad
    const pad = root.querySelector('#ksPad');
    if (pad) {
      const dots = root.querySelectorAll('#ksDots i'); let code = '';
      pad.querySelectorAll('.pin-key').forEach(k => {
        if (k.classList.contains('blank')) return;
        k.addEventListener('click', () => {
          if (k.hasAttribute('data-back')) { code = code.slice(0, -1); }
          else if (code.length < 4) { code += '0'; }
          dots.forEach((d,i) => d.classList.toggle('on', i < code.length));
          if (code.length === 4) {
            const vid = pad.getAttribute('data-vid');
            setTimeout(() => window.setEngine(vid, window.__ksAction || 'immobilized'), 220);
          }
        });
      });
    }

    // OTP auto-advance
    root.querySelectorAll('[data-otp]').forEach(wrap => {
      const inputs = [...wrap.querySelectorAll('input')];
      inputs.forEach((inp, i) => {
        inp.addEventListener('input', () => {
          inp.value = inp.value.replace(/\D/g,'').slice(0,1);
          inp.classList.toggle('filled', !!inp.value);
          if (inp.value && inputs[i+1]) inputs[i+1].focus();
        });
        inp.addEventListener('keydown', (e) => { if (e.key === 'Backspace' && !inp.value && inputs[i-1]) inputs[i-1].focus(); });
      });
    });
  }

  buildIndex();
  let start = 'splash';
  try { const s = localStorage.getItem('trackr_screen'); if (s && window.SCREENS[s]) start = s; } catch (e) {}
  render(start);
})();
