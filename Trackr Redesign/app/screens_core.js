/* Trackr — core screens. window.SCREENS[id] = ctx => ({tab, html, bare}) */
(function () {
  const ic = window.ic, UI = window.UI, D = window.DATA;
  const S = (window.SCREENS = window.SCREENS || {});

  let _mid = 0;
  const markSVG = (size, glow) => { const gid = 'tg' + (++_mid); return `<span class="mark ${glow?'mark-glow':''}" style="width:${size}px;height:${size}px">
    <svg viewBox="0 0 100 100" width="${size}" height="${size}">
      <defs><linearGradient id="${gid}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#C2F03C"/><stop offset="1" stop-color="#FF2D6E"/></linearGradient></defs>
      <circle cx="50" cy="46" r="39" fill="none" stroke="url(#${gid})" stroke-width="2" opacity="0.18"/>
      <path d="M40.76 71.4 A27 27 0 1 1 59.24 71.4" fill="none" stroke="url(#${gid})" stroke-width="6" stroke-linecap="round"/>
      <path d="M43.7 53 L50 87 L56.3 53 Z" fill="url(#${gid})"/>
      <circle cx="50" cy="46" r="7.6" fill="url(#${gid})"/>
    </svg></span>`; };
  window.markSVG = markSVG;
  const wordmark = (s) => `<span class="wordmark" style="font-size:${s||20}px">T<span style="letter-spacing:.42em">RACK</span><span class="wm-r2">R</span></span>`;
  window.wordmark = wordmark;

  /* ---------- SPLASH ---------- */
  S.splash = () => ({ bare:true, html:`
    <div class="screen-pad splash" data-theme-lock="dark">
      <div class="splash-center">
        <div class="splash-radar">
          <span class="ripple"></span><span class="ripple r2"></span><span class="ripple r3"></span>
          ${markSVG(108,true)}
        </div>
        <div style="margin-top:38px">${wordmark(26)}</div>
        <div class="t-body muted splash-tag">The community that watches over every vehicle.</div>
      </div>
      <div class="splash-foot">
        <button class="btn btn-amber btn-lg btn-block" data-nav="onboard">Get started</button>
        <button class="btn btn-ghost btn-lg btn-block" data-nav="signin" style="margin-top:10px">I already have an account</button>
      </div>
    </div>`});

  /* ---------- ONBOARDING ---------- */
  S.onboard = () => ({ bare:true, html:`
    <div class="screen-pad onboard">
      <div class="ob-hero">
        ${UI.mapBg({cls:'mapbg-onboard', inner:`
          <div class="ob-pulse"><span class="ping"></span><span class="ping p2"></span>${ic('radar',26)}</div>
          <div class="ob-chip ob-chip-1">${ic('pin',13)} 0.4 mi away</div>
          <div class="ob-chip ob-chip-2">${ic('alert',13)} Plate match</div>
        `})}
        <div class="ob-fade"></div>
      </div>
      <div class="ob-body">
        <div class="t-eyebrow">The Flare Network</div>
        <h1 class="t-display ob-title">When one car is stolen,<br>the whole city looks.</h1>
        <p class="t-body muted ob-sub">Report a vehicle and every Trackr nearby quietly scans for it. The moment it passes someone, you get a location — no cameras, no waiting.</p>
        <div class="ob-rows">
          ${[['shield','Always-on guardians','1,840 phones watching near you right now'],
             ['broadcast','Instant broadcast','A plate goes out to everyone in a 20-mile radius'],
             ['pin','Private by design','You only ever see alerts — never people']].map(r=>`
            <div class="ob-row"><span class="ob-ic">${ic(r[0],20)}</span><div><div class="t-h" style="font-size:15px">${r[1]}</div><div class="t-body muted" style="font-size:13px">${r[2]}</div></div></div>`).join('')}
        </div>
      </div>
      <div class="ob-foot">
        <button class="btn btn-amber btn-lg btn-block" data-nav="register">Create free account</button>
        <button class="btn btn-soft btn-lg btn-block" data-nav="search" style="margin-top:10px">Look up a plate first</button>
      </div>
    </div>`});

  /* ---------- PUBLIC SEARCH ---------- */
  S.search = () => ({ bare:true, html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ back:'onboard', title:'Check a vehicle', eyebrow:'Public lookup',
        sub:'VIN, plate or registration — anyone can search, free.' })}
      <div class="screen-pad">
        <div class="searchbar">${ic('search',20)}<input class="field searchbar-input" value="EVX-001-NG" readonly><button class="searchbar-go" data-nav="search">${ic('chevR',20)}</button></div>
        <div class="seg" style="margin:14px 0 20px">
          <button class="on">Plate</button><button>VIN</button><button>Reg №</button>
        </div>
        <!-- result: a network hit -->
        <div class="card result-card">
          <div class="result-flag">${ic('alert',16)} Flagged on the Flare Network</div>
          <div class="result-head">
            <div class="vehthumb vt-stolen">${ic('car',26)}</div>
            <div style="flex:1">
              <div class="t-title" style="font-size:18px">Tesla Model 3</div>
              <div class="t-mono faint" style="font-size:12px;margin-top:3px">EVX-001-NG · 2023 · White</div>
            </div>
            ${UI.vehDot('stolen')}
          </div>
          <div class="result-grid">
            <div><div class="rg-l">Status</div><div class="rg-v amber">Reported stolen</div></div>
            <div><div class="rg-l">Reported</div><div class="rg-v">4 min ago</div></div>
            <div><div class="rg-l">Last seen</div><div class="rg-v">Yaba, Lagos</div></div>
            <div><div class="rg-l">Sightings</div><div class="rg-v">3 guardians</div></div>
          </div>
          <div class="result-note">${ic('shield',16)} If you see this vehicle, do not approach. Report a sighting and authorities are notified.</div>
          <button class="btn btn-danger btn-block" data-nav="sighting" style="margin-top:14px">${ic('pin',18)} I’ve seen this vehicle</button>
        </div>
        <div class="upsell">
          <div>
            <div class="t-h" style="font-size:15px">Protect your own vehicles</div>
            <div class="t-body muted" style="font-size:13px;margin-top:3px">Add a car, arm it, and the network guards it 24/7.</div>
          </div>
          <button class="btn btn-amber btn-sm" data-nav="signin">Start</button>
        </div>
      </div>
    </div>`});

  /* ---------- SIGN IN ---------- */
  S.signin = () => ({ bare:true, html:`
    <div class="screen-scroll noscroll auth">
      <div class="screen-pad">
        <button class="hb-back auth-back" data-nav="onboard">${ic('arrowL',22)}</button>
        <div class="auth-brand">${markSVG(46)} ${wordmark(18)}</div>
        <h1 class="t-display auth-title">Join the network</h1>
        <p class="t-body muted" style="margin:8px 0 26px">Free forever. Premium adds live tracking & analytics.</p>
        <label class="lbl">Email</label>
        <div class="field-ic">${ic('mail',18)}<input class="field" placeholder="you@email.com" value="emmanuel@email.com"></div>
        <div style="display:flex;align-items:center;justify-content:space-between;margin-top:14px"><label class="lbl" style="margin:0">Password</label><span class="amber" data-nav="forgot" style="font-size:12px;font-weight:600;cursor:pointer">Forgot?</span></div>
        <div class="field-ic" style="margin-top:7px">${ic('lock',18)}<input class="field" type="password" value="123456789"><button class="field-eye">${ic('eye',18)}</button></div>
        <button class="btn btn-amber btn-lg btn-block" data-nav="fleet" style="margin-top:22px">Continue</button>
        <div class="auth-or"><span>or</span></div>
        <button class="btn btn-ghost btn-block" data-nav="fleet">${ic('key',18)} Continue with Passkey</button>
        <div class="auth-foot t-body muted">New to Trackr? <span class="amber" data-nav="register">Create an account</span><br><span style="font-size:11.5px">By continuing you agree to protect the network. <span class="amber">Terms</span> · <span class="amber">Privacy</span></span></div>
      </div>
    </div>`});

  /* ---------- FLEET (tab) ---------- */
  S.fleet = () => {
    const cards = D.vehicles.map(v => `
      <button class="vehcard" data-nav="vehicle" data-id="${v.id}">
        <div class="vehthumb" style="--vc:${v.color}">${ic('car',26)}</div>
        <div class="vehcard-main">
          <div class="vehcard-top"><span class="t-h" style="font-size:15px">${v.name}</span>${UI.vehDot(v.status)}</div>
          <div class="t-mono faint vehcard-sub">${v.plate}</div>
          <div class="vehcard-meta">
            <span>${ic('pin',13)} ${v.addr}</span>
            <span>${v.status==='active'?`${ic('gauge',13)} ${v.speed} mph`:`${ic('clock',13)} ${v.updated}`}</span>
          </div>
        </div>
        <span class="vehcard-chev">${ic('chevR',18)}</span>
      </button>`).join('');
    return { tab:'fleet', html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ title:'My Fleet', compact:true,
          right: UI.actionBtn('search','asearch') + UI.actionBtn('plus','vehicle') })}
        <div class="screen-pad">
          <div class="fleet-stat card">
            <div class="fs-cell"><div class="fs-k t-display">4</div><div class="fs-l">Vehicles</div></div>
            <div class="fs-div"></div>
            <div class="fs-cell"><div class="fs-k t-display" style="color:var(--safe)">2</div><div class="fs-l">Active</div></div>
            <div class="fs-div"></div>
            <div class="fs-cell"><div class="fs-k t-display" style="color:var(--ember)">1</div><div class="fs-l">Alert</div></div>
            <div class="fs-div"></div>
            <div class="fs-cell"><div class="fs-k t-display">412<span class="fs-u">mi</span></div><div class="fs-l">This week</div></div>
          </div>
          <div class="chips" style="margin:18px 0 6px">
            <button class="chip on">All <span class="ct">4</span></button>
            <button class="chip">Active <span class="ct">2</span></button>
            <button class="chip">Parked <span class="ct">1</span></button>
            <button class="chip">Alert <span class="ct">1</span></button>
          </div>
          <div class="vehlist">${cards}</div>
        </div>
        <button class="fab" data-nav="vehicle">${ic('plus',24)}</button>
      </div>`};
  };

  /* ---------- VEHICLE DETAIL ---------- */
  S.vehicle = (ctx) => {
    const v = D.vehicles.find(x => x.id === (ctx&&ctx.id)) || D.vehicles[0];
    const stolen = v.status === 'stolen';
    window.SCREENS._lastVeh = v.id;
    const dev = v.device || {};
    const sig = n => `<span class="sig-bars">${[1,2,3,4].map(i=>`<i class="${i<=n?'on':''}"></i>`).join('')}</span>`;
    const trkPanel = v.tracker ? `
      <div class="trk-panel">
        <div class="trk-head">
          <span class="ic">${ic('chip',20)}</span>
          <div style="flex:1"><div class="t-h" style="font-size:15px">Tracker controls</div><div class="t-body muted" style="font-size:12px">${dev.model||'Trackr One'} · live</div></div>
          <span class="pro">PREMIUM</span>
        </div>
        <div class="trk-dev">
          <div class="dchip"><span class="dk">${ic('signal',13)} Signal</span><span class="dv">${sig(dev.signal||4)} Good</span></div>
          <div class="dchip"><span class="dk">${ic('chip',13)} Device</span><span class="dv">${dev.battery||88}%</span></div>
          <div class="dchip"><span class="dk">${ic('history',13)} Synced</span><span class="dv">8s ago</span></div>
        </div>
        <div class="trk-grid">
          <button class="trk-tile" data-nav="locate" data-id="${v.id}"><span class="ti">${ic('target',20)}</span><span class="tl">Locate now</span><span class="ts">Live position</span></button>
          <button class="trk-tile" data-nav="geofence" data-id="${v.id}"><span class="ti">${ic('fence',20)}</span><span class="tl">Geofences</span><span class="ts">${v.geofences||0} zones</span></button>
          <button class="trk-tile" data-nav="speedlimit" data-id="${v.id}"><span class="ti">${ic('speed',20)}</span><span class="tl">Speed alerts</span><span class="ts">${v.speedLimit?v.speedLimit+' mph':'Off'}</span></button>
          <button class="trk-tile" data-nav="trips" data-id="${v.id}"><span class="ti">${ic('route',20)}</span><span class="tl">Trip history</span><span class="ts">Replay routes</span></button>
          <button class="trk-tile" data-nav="share_loc" data-id="${v.id}"><span class="ti">${ic('share',20)}</span><span class="tl">Share</span><span class="ts">Temp. link</span></button>
          <button class="trk-tile" data-nav="health" data-id="${v.id}"><span class="ti">${ic('fuel',20)}</span><span class="tl">Health</span><span class="ts">Battery & device</span></button>
          <button class="trk-tile kill span2" data-nav="killswitch" data-id="${v.id}"><span class="ti">${ic('power',20)}</span><span style="flex:1"><span class="tl">Engine kill switch</span><span class="ts">Immobilize when parked</span></span>${ic('chevR',18)}</button>
        </div>
      </div>`
    : `
      <div class="trk-locked">
        <div class="lk">${ic('chip',26)}</div>
        <div class="t-h">No tracker on this vehicle</div>
        <p>Pair a Trackr device to unlock live location, geofencing, the engine kill switch and trip history.</p>
        <button class="btn btn-amber btn-block" data-nav="set_devices">${ic('qr',18)} Pair a tracker</button>
      </div>`;
    return { html:`
      <div class="screen-scroll noscroll">
        <div class="veh-hero ${stolen?'veh-hero-alert':''}">
          ${UI.mapBg({cls:'mapbg-hero', inner:`<div class="veh-marker"><span class="vm-pulse"></span>${ic('pin',20)}</div>`})}
          <div class="veh-hero-bar">
            <button class="iconbtn glass" data-nav="fleet">${ic('arrowL',20)}</button>
            <button class="iconbtn glass">${ic('dots',20)}</button>
          </div>
          <div class="veh-hero-foot">
            <div class="vh-title"><div class="t-display" style="font-size:24px">${v.name}</div><div class="t-mono faint" style="font-size:13px;margin-top:4px">${v.make} ${v.model} · ${v.year} · ${v.plate}</div></div>
            ${UI.vehDot(v.status)}
          </div>
        </div>
        <div class="screen-pad veh-body">
          ${stolen ? `<div class="stolen-banner">
            <div class="sb-pulse">${ic('broadcast',22)}</div>
            <div style="flex:1"><div class="t-h" style="font-size:15px">Broadcasting to 1,840 guardians</div><div class="t-body" style="font-size:13px;opacity:.85">Last ping ${v.updated} · ${v.addr}</div></div>
            <button class="btn btn-soft btn-sm" data-nav="broadcast">View</button>
          </div>` : ''}
          <div class="veh-stats">
            <div class="tile"><div class="k">${v.status==='active'?v.speed:'0'}<span class="tile-u">mph</span></div><div class="l">Speed</div></div>
            <div class="tile"><div class="k">${v.battery??v.fuel}<span class="tile-u">%</span></div><div class="l">${v.battery!=null?'Battery':'Fuel'}</div></div>
            <div class="tile"><div class="k">${v.distance}<span class="tile-u">mi</span></div><div class="l">Trip total</div></div>
          </div>
          <div class="card veh-info">
            ${[['pin','Location',v.addr],['gauge','Status',v.status[0].toUpperCase()+v.status.slice(1)],['route','VIN',v.vin],['clock','Updated',v.updated]].map((r,i)=>`
              <div class="row"><span class="vi-ic">${ic(r[0],18)}</span><span class="t-body muted vi-l">${r[1]}</span><span class="t-mono vi-v">${r[2]}</span></div>`).join('')}
          </div>
          ${trkPanel}
          <div class="veh-actions" style="margin-top:14px">
            <button class="btn btn-ghost" data-nav="map">${ic('map',18)} Live map</button>
            <button class="btn btn-ghost" data-nav="trips" data-id="${v.id}">${ic('route',18)} Trips</button>
          </div>
          ${stolen
            ? `<button class="btn btn-soft btn-lg btn-block" data-nav="recovered" style="margin-top:12px;color:var(--safe)">${ic('check',18)} Mark as recovered</button>`
            : `<button class="btn report-btn btn-lg btn-block" data-nav="report" style="margin-top:12px">${ic('alert',18)} Report stolen</button>`}
        </div>
      </div>`};
  };

  /* ---------- MAP (tab) ---------- */
  S.map = () => ({ tab:'map', bare:false, html:`
    <div class="screen-scroll noscroll map-screen">
      ${UI.mapBg({cls:'mapbg-full', inner:`
        ${D.vehicles.map((v,i)=>`<div class="mk mk-${i}" style="--mc:${v.color}">${v.status==='active'?'<span class="mk-pulse"></span>':''}${ic(v.status==='stolen'?'alert':'car',16)}</div>`).join('')}
        <div class="mk mk-alert"><span class="mk-pulse big"></span>${ic('radar',16)}</div>
      `})}
      <div class="map-top">
        <div class="map-pill"><span class="dot" style="background:var(--safe)"></span>3 of 4 online</div>
        <button class="iconbtn glass">${ic('sliders',20)}</button>
      </div>
      <div class="map-card card">
        <div class="map-card-grab"></div>
        <div class="map-card-head"><div class="t-h">Near you</div><button class="seg-mini" data-nav="alerts">Network ${ic('chevR',14)}</button></div>
        <div class="map-near">
          <div class="near-row"><span class="near-ic alert">${ic('alert',16)}</span><div style="flex:1"><div class="t-h" style="font-size:14px">White Tesla Model 3 · stolen</div><div class="t-body faint" style="font-size:12px">0.4 mi · heading north</div></div><button class="btn btn-danger btn-sm" data-nav="sighting">Spotted</button></div>
          <div class="near-row"><span class="near-ic">${ic('car',16)}</span><div style="flex:1"><div class="t-h" style="font-size:14px">Daily — Corolla</div><div class="t-body faint" style="font-size:12px">Active · 38 mph · Lekki</div></div><button class="btn btn-soft btn-sm" data-nav="vehicle">Open</button></div>
        </div>
      </div>
    </div>`});

  /* ---------- STATS (tab) ---------- */
  S.stats = () => {
    const sp = D.stats.spark, max = Math.max(...sp);
    const bars = sp.map(v=>`<span class="bar" style="height:${(v/max*100)}%"></span>`).join('');
    return { tab:'stats', html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ title:'Analytics', compact:true, eyebrow:'This week',
          right: UI.actionBtn('share') })}
        <div class="screen-pad">
          <div class="card stat-hero">
            <div class="sh-top"><div><div class="t-display" style="font-size:38px">412<span style="font-size:18px;color:var(--text-3)"> mi</span></div><div class="t-body muted" style="font-size:13px">Distance driven · +18% vs last week</div></div><span class="pill is-active"><span class="dot"></span>On track</span></div>
            <div class="spark">${bars}</div>
            <div class="spark-x"><span>Mon</span><span>Wed</span><span>Fri</span><span>Sun</span></div>
          </div>
          <div class="stat-grid">
            <div class="tile"><div class="k">28</div><div class="l">Trips</div></div>
            <div class="tile"><div class="k">3.4<span class="tile-u">h</span></div><div class="l">Drive time</div></div>
            <div class="tile"><div class="k">41<span class="tile-u">mph</span></div><div class="l">Avg speed</div></div>
            <div class="tile"><div class="k">2</div><div class="l">Active now</div></div>
          </div>
          <div class="card guardian-card">
            <div class="gc-head">${markSVG(34)}<div style="flex:1"><div class="t-h" style="font-size:15px">Your Guardian impact</div><div class="t-body muted" style="font-size:12px">Time you’ve spent protecting the network</div></div></div>
            <div class="gc-row"><div class="gc-big t-display">14</div><div class="gc-lbl">plates<br>scanned</div><div class="gc-big t-display" style="color:var(--safe)">2</div><div class="gc-lbl">cars helped<br>recover</div></div>
            <div class="gc-bar"><span style="width:92%"></span></div>
            <div class="t-body muted" style="font-size:12px;margin-top:8px">Network recovery rate <b class="amber">92%</b> within 48 hours</div>
          </div>
          <div class="upsell" style="margin-top:16px">
            <div><div class="t-h" style="font-size:15px">Unlock route history</div><div class="t-body muted" style="font-size:13px;margin-top:3px">Trips, geofences & live tracking</div></div>
            <button class="btn btn-amber btn-sm" data-nav="paywall">${ic('crown',16)} Premium</button>
          </div>
        </div>
      </div>`};
  };

  /* ---------- PROFILE (tab) ---------- */
  S.profile = () => ({ tab:'profile', html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ title:'Profile', compact:true, right: UI.actionBtn('settings','settings') })}
      <div class="screen-pad">
        <div class="card prof-head">
          <div class="prof-av">EA<span class="prof-ring"></span></div>
          <div style="flex:1"><div class="t-title" style="font-size:18px">${D.user.name}</div><div class="t-body muted" style="font-size:13px">${D.user.handle} · ${D.user.city}</div></div>
          <span class="pill is-amber">${ic('crown',13)} Premium</span>
        </div>
        <div class="card guardian-badge" data-nav="alerts">
          <div class="gb-orb"><span class="gb-ping"></span>${ic('shield',22)}</div>
          <div style="flex:1"><div class="t-h" style="font-size:15px">Guardian mode is on</div><div class="t-body muted" style="font-size:12px">Quietly scanning for stolen vehicles near you</div></div>
          <span class="switch on"><span></span></span>
        </div>
        <div class="prof-section">
          ${[['crown','Subscription','Premium · renews Apr 14','set_billing',true],
             ['chip','My devices','3 trackers paired','set_devices'],
             ['bell','Alert preferences','Radius, sound & quiet hours','set_notif'],
             ['shield','Privacy & data','You control everything','set_privacy'],
             ['settings','All settings','Account, security & more','settings'],
             ['headset','Help & safety','Report, support, emergency','set_help']].map(r=>`
            <button class="prow ${r[4]?'prow-amber':''}" ${r[3]?`data-nav="${r[3]}"`:''}>
              <span class="prow-ic">${ic(r[0],20)}</span>
              <span style="flex:1;text-align:left"><span class="t-h prow-t">${r[1]}</span><span class="t-body muted prow-s">${r[2]}</span></span>
              ${ic('chevR',18)}
            </button>`).join('')}
        </div>
        <button class="btn btn-ghost btn-block" data-nav="splash" style="margin-top:8px">Sign out</button>
      </div>
    </div>`});

  /* ---------- PAYWALL ---------- */
  S.paywall = () => ({ bare:true, html:`
    <div class="screen-scroll noscroll paywall">
      <div class="screen-pad">
        <button class="iconbtn glass paywall-x" data-nav="fleet">${ic('x',20)}</button>
        <div class="pw-crown">${markSVG(56,true)}</div>
        <h1 class="t-display pw-title">Trackr Premium</h1>
        <p class="t-body muted pw-sub">The network protects everyone for free. Premium gives <i>you</i> the full picture.</p>
        <div class="pw-feats">
          ${[['pin','Live location','Real-time tracking, every few seconds'],
             ['route','Route history','Replay every trip, set geofences'],
             ['stats','Deep analytics','Driving scores, costs & insights'],
             ['zap','Priority broadcast','Your alerts reach the network first']].map(f=>`
            <div class="pw-feat"><span class="pw-fic">${ic(f[0],19)}</span><div><div class="t-h" style="font-size:14px">${f[1]}</div><div class="t-body muted" style="font-size:12px">${f[2]}</div></div></div>`).join('')}
        </div>
        <div class="pw-plans">
          <button class="pw-plan on"><div class="ppl-top"><span class="t-h">Yearly</span><span class="pw-save">Save 40%</span></div><div class="t-display ppl-price">₦1,200<span>/mo</span></div><div class="t-body faint" style="font-size:12px">Billed ₦14,400/yr</div></button>
          <button class="pw-plan"><div class="ppl-top"><span class="t-h">Monthly</span></div><div class="t-display ppl-price">₦2,000<span>/mo</span></div><div class="t-body faint" style="font-size:12px">Cancel anytime</div></button>
        </div>
        <button class="btn btn-amber btn-lg btn-block" data-nav="fleet">${ic('crown',18)} Start 7-day free trial</button>
        <div class="t-body faint pw-fine">Then ₦14,400/yr · Cancel anytime · Network features stay free</div>
      </div>
    </div>`});

})();
