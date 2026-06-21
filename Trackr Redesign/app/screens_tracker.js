/* Trackr — premium tracker controls (per vehicle, hardware-backed) */
(function () {
  const ic = window.ic, UI = window.UI, D = window.DATA;
  const S = window.SCREENS;
  const veh = id => D.vehicles.find(v => v.id === id) || D.vehicles[0];

  // transient engine state per vehicle
  S._engine = S._engine || {};
  window.setEngine = (vid, state) => { S._engine[vid] = state; window.go('killswitch', { id: vid }); };
  const engineOf = v => S._engine[v.id] || (v.status === 'stolen' ? 'immobilized' : 'running');

  const sig = n => `<span class="sig-bars">${[1,2,3,4].map(i=>`<i class="${i<=n?'on':''}"></i>`).join('')}</span>`;

  /* mini detailed map for sub-screens */
  function miniMap(h, inner) {
    return `<div class="geo-map" style="height:${h}px">${window.MAPART()}${inner||''}</div>`;
  }

  /* ---------- LOCATE NOW ---------- */
  S.locate = (ctx) => {
    const v = veh(ctx && ctx.id);
    return { bare:true, html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'vehicle', backId:v.id, title:'Locate', eyebrow:'Live position',
          sub:`${v.name} · updated just now` })}
        <div class="screen-pad">
          ${miniMap(230, `
            <div class="pmap-veh" style="--mc:${v.color}; left:54%; top:50%"><span class="pin">${ic('car',22)}</span><span class="tag"><span class="tdot"></span>${v.name.replace('Daily — ','')}</span></div>
            <div class="pmap-you" style="left:30%; top:64%"><span class="halo"></span><span class="dot"></span><span class="ulabel">You</span></div>
            <button class="pmap-rbtn locate" id="locateMe" style="position:absolute; right:12px; bottom:12px; width:46px; height:46px">${ic('target',22)}</button>`)}
          <div class="locate-coords">
            <div class="lc"><div class="k">Coordinates</div><div class="v">6.4281, 3.4219</div></div>
            <div class="lc"><div class="k">Accuracy</div><div class="v">±4 m</div></div>
          </div>
          <div class="note safe">${ic('check',16)} GPS lock strong · ${sig(4)} tracker online, last sync <b>8 sec ago</b>.</div>
          <div class="veh-actions" style="margin-top:16px">
            <button class="btn btn-amber">${ic('nav',18)} Navigate</button>
            <button class="btn btn-ghost" data-nav="share_loc" data-id="${v.id}">${ic('share',18)} Share</button>
          </div>
          <button class="btn btn-soft btn-block" style="margin-top:10px" id="locateRefresh">${ic('history',18)} Refresh position</button>
        </div>
      </div>`};
  };

  /* ---------- GEOFENCING ---------- */
  S.geofence = (ctx) => {
    const v = veh(ctx && ctx.id);
    const mine = D.geofences.filter(g => g.vehicle === v.id);
    const list = (mine.length ? mine : D.geofences);
    const kindIc = { home:'home', school:'school', work:'bag' };
    const rows = list.map(g => `
      <div class="geo-row">
        <span class="geo-ic ${g.kind}">${ic(kindIc[g.kind],22)}</span>
        <div class="geo-tx">
          <div class="geo-t">${g.name}</div>
          <div class="geo-s"><span>${ic('pin',12)} ${g.addr}</span><span>${g.radius} m radius</span><span>${[g.on.enter&&'Arrive',g.on.exit&&'Leave'].filter(Boolean).join(' · ')||'Muted'}</span></div>
        </div>
        <span class="switch sm ${g.active?'on':''}" data-toggle><span></span></span>
      </div>`).join('');
    return { bare:true, html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'vehicle', backId:v.id, title:'Geofences', eyebrow:'Safe zones',
          sub:'Get a quiet alert when this car arrives or leaves a place.' })}
        <div class="screen-pad">
          ${miniMap(200, `
            <div class="geo-circle" style="width:150px; height:150px"><span class="gc-dot"></span></div>`)}
          ${rows}
          <button class="btn btn-amber btn-lg btn-block" data-nav="geofence_edit" data-id="${v.id}" style="margin-top:6px">${ic('plus',18)} Create a geofence</button>
        </div>
      </div>`};
  };

  /* ---------- CREATE / EDIT GEOFENCE ---------- */
  S.geofence_edit = (ctx) => {
    const v = veh(ctx && ctx.id);
    return { bare:true, html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'geofence', backId:v.id, title:'New geofence', eyebrow:'Set a zone' })}
        <div class="screen-pad">
          ${miniMap(200, `<div class="geo-circle" id="geoCircle" style="width:130px; height:130px"><span class="gc-dot"></span></div>`)}
          <label class="lbl">Zone name</label>
          <div class="field-ic">${ic('pin',18)}<input class="field" value="Grandma's house"></div>
          <label class="lbl" style="margin-top:16px">Type</label>
          <div class="kind-grid">
            <button class="kind-opt on">${ic('home',22)} Home</button>
            <button class="kind-opt">${ic('school',22)} School</button>
            <button class="kind-opt">${ic('bag',22)} Work</button>
          </div>
          <label class="lbl" style="margin-top:18px">Radius</label>
          <div class="range-row"><span class="range-val" id="geoRadVal">300<small> m</small></span><span class="faint" style="font-size:12px">approx. ½ block</span></div>
          <input type="range" class="range" id="geoRange" min="100" max="1000" step="50" value="300" data-radius-target="geoCircle" data-radius-label="geoRadVal">
          <div class="list" style="margin-top:18px">
            <div class="lrow static"><span class="lrow-ic amber">${ic('pin',20)}</span><span class="lrow-tx"><span class="lrow-t">Alert on arrival</span><span class="lrow-s">When the car enters this zone</span></span><span class="switch sm on" data-toggle><span></span></span></div>
            <div class="lrow static"><span class="lrow-ic amber">${ic('upright',20)}</span><span class="lrow-tx"><span class="lrow-t">Alert on leaving</span><span class="lrow-s">When the car exits this zone</span></span><span class="switch sm on" data-toggle><span></span></span></div>
          </div>
          <button class="btn btn-amber btn-lg btn-block" data-nav="geofence" data-id="${v.id}" style="margin-top:18px">${ic('check',18)} Save geofence</button>
        </div>
      </div>`};
  };

  /* ---------- TRIP HISTORY ---------- */
  S.trips = (ctx) => {
    const v = veh(ctx && ctx.id);
    const mine = D.trips.filter(t => t.veh === v.id);
    const list = mine.length ? mine : D.trips;
    const scoreCls = s => s>=88?'score-hi':s>=78?'score-mid':'score-lo';
    const rows = list.map(t => `
      <button class="trip-row" data-nav="trip" data-id="${t.id}">
        <div class="trip-route">
          <div class="trip-when">${t.date} · ${t.start}</div>
          <div class="trip-pts"><span class="trip-dot b"></span><span class="trip-place">${t.from}</span><span class="trip-line"></span><span class="trip-dot"></span><span class="trip-place">${t.to}</span></div>
          <div class="trip-meta"><span>${ic('route',13)} ${t.dist} mi</span><span>${ic('clock',13)} ${t.dur}</span><span>${ic('gauge',13)} ${t.top} mph</span></div>
        </div>
        <span class="trip-score ${scoreCls(t.score)}">${t.score}</span>
      </button>`).join('');
    return { bare:true, html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'vehicle', backId:v.id, title:'Trip history', eyebrow:'Where it’s been',
          right: UI.actionBtn('cal') })}
        <div class="screen-pad">
          <div class="net-stat3" style="margin-top:4px">
            <div class="tile"><div class="k">${list.length}</div><div class="l">Trips</div></div>
            <div class="tile"><div class="k">${list.reduce((a,t)=>a+t.dist,0).toFixed(0)}<span class="tile-u">mi</span></div><div class="l">Distance</div></div>
            <div class="tile"><div class="k" style="color:var(--safe)">${Math.round(list.reduce((a,t)=>a+t.score,0)/list.length)}</div><div class="l">Avg score</div></div>
          </div>
          <div class="sec-h"><span class="t-eyebrow">Recent trips</span></div>
          ${rows}
        </div>
      </div>`};
  };

  /* ---------- TRIP DETAIL (replay) ---------- */
  S.trip = (ctx) => {
    const t = D.trips.find(x => x.id === (ctx&&ctx.id)) || D.trips[0];
    const evs = [
      ...(t.events||[]).map(e => ({ ic:'alert', cls:'warn', t:e, s:'Logged by tracker' })),
      { ic:'pin', cls:'ok', t:`Arrived · ${t.to}`, s:t.end, time:t.end },
      { ic:'gauge', cls:'info', t:`Top speed ${t.top} mph`, s:'Within limit', time:'—' },
      { ic:'play', cls:'info', t:`Departed · ${t.from}`, s:t.start, time:t.start },
    ];
    return { bare:true, html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'trips', backId:t.veh, title:'Trip detail', eyebrow:`${t.date} · ${t.start}–${t.end}` })}
        <div class="screen-pad">
          <div class="replay">${window.MAPART()}
            <svg viewBox="0 0 368 230" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">
              <path d="M40 180 C 110 150 130 90 200 90 C 260 90 280 60 320 48" fill="none" stroke="var(--amber-500)" stroke-width="4" stroke-linecap="round" stroke-dasharray="6 7"/>
            </svg>
            <div class="pmap-you" style="left:11%; top:78%"><span class="dot" style="background:var(--safe);box-shadow:0 0 0 2px rgba(47,179,122,.4)"></span></div>
            <div class="pmap-veh" style="--mc:var(--amber-500); left:87%; top:21%"><span class="pin">${ic('pin',20)}</span></div>
          </div>
          <div class="replay-ctrl">
            <button class="replay-play">${ic('play',20)}</button>
            <span class="rp-time">12:31</span>
            <span class="rp-track"><span></span></span>
            <span class="rp-time">${t.dur}</span>
          </div>
          <div class="net-stat3">
            <div class="tile"><div class="k">${t.dist}<span class="tile-u">mi</span></div><div class="l">Distance</div></div>
            <div class="tile"><div class="k">${t.avg}<span class="tile-u">mph</span></div><div class="l">Avg speed</div></div>
            <div class="tile"><div class="k" style="color:var(--safe)">${t.score}</div><div class="l">Drive score</div></div>
          </div>
          <div class="sec-h"><span class="t-eyebrow">What happened</span></div>
          <div class="card" style="padding:4px 16px">
            ${evs.map(e=>`<div class="evt"><span class="evt-ic ${e.cls}">${ic(e.ic,16)}</span><div class="evt-tx"><div class="evt-t">${e.t}</div><div class="evt-s">${e.s}</div></div><span class="evt-time">${e.time||''}</span></div>`).join('')}
          </div>
        </div>
      </div>`};
  };

  /* ---------- ENGINE KILL SWITCH / IMMOBILIZER ---------- */
  S.killswitch = (ctx) => {
    const v = veh(ctx && ctx.id);
    const state = engineOf(v);
    const immobilized = state === 'immobilized';
    const moving = v.status === 'active' && !immobilized;
    return { bare:true, html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'vehicle', backId:v.id, title:'Engine control', eyebrow:'Immobilizer' })}
        <div class="screen-pad">
          <div class="trk-status ${immobilized?'off':'on'}">
            <span class="so">${ic('power',26)}</span>
            <div style="flex:1">
              <div class="t-h">Engine ${immobilized?'immobilized':'running'}</div>
              <div class="ss">${immobilized?'Vehicle cannot be started until you restore it.':`${v.name} · ${v.addr}`}</div>
            </div>
          </div>

          ${moving ? `<div class="note warn">${ic('alert',16)} This vehicle is moving at <b>${v.speed} mph</b>. For safety, immobilizing stays disabled until it’s fully stopped.</div>` : ''}

          <div id="ksControl" style="margin-top:18px; ${moving?'opacity:.5; pointer-events:none':''}">
            ${immobilized ? `
              <p class="t-body muted" style="font-size:13.5px; margin:0 0 16px">Restore the engine to let the vehicle start normally again. You’ll confirm with your PIN.</p>
              <div class="slide" data-slide data-action="running" data-restore><div class="slide-fill"></div><div class="slide-label">Slide to restore engine →</div><div class="slide-thumb">${ic('power',22)}</div></div>
            ` : `
              <p class="t-body muted" style="font-size:13.5px; margin:0 0 16px">Cuts power to the starter so the car can’t be driven off. Use only when the vehicle is parked and unattended.</p>
              <div class="slide" data-slide data-action="immobilized"><div class="slide-fill"></div><div class="slide-label">Slide to immobilize engine →</div><div class="slide-thumb">${ic('power',22)}</div></div>
            `}
            <div class="note" style="margin-top:16px">${ic('shield',16)} Protected by your 4-digit Trackr PIN and your device biometrics.</div>
          </div>

          <div id="ksPin" style="display:none; text-align:center; margin-top:10px">
            <div class="auth-icon" style="margin:8px auto 16px">${ic('lock',26)}</div>
            <div class="t-h" style="font-size:18px" id="ksPinTitle">Enter your PIN</div>
            <div class="t-body muted" style="font-size:13px; margin-top:6px">Confirm you want to change the engine state.</div>
            <div class="pin-dots" id="ksDots"><i></i><i></i><i></i><i></i></div>
            <div class="pin-pad" id="ksPad" data-vid="${v.id}">
              ${[1,2,3,4,5,6,7,8,9].map(n=>`<button class="pin-key">${n}</button>`).join('')}
              <button class="pin-key blank"></button>
              <button class="pin-key">0</button>
              <button class="pin-key" data-back>${ic('chevL',22)}</button>
            </div>
          </div>
        </div>
      </div>`};
  };

  /* ---------- SPEED LIMIT ---------- */
  S.speedlimit = (ctx) => {
    const v = veh(ctx && ctx.id);
    const lim = v.speedLimit || 80;
    return { bare:true, html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'vehicle', backId:v.id, title:'Speed alerts', eyebrow:'Set a ceiling' })}
        <div class="screen-pad">
          <div class="card bigstat">
            <div><span class="bk" id="spVal">${lim}</span><span class="bu"> mph</span></div>
            <div class="bl">Alert me when ${v.name.replace('Daily — ','')} goes over this</div>
          </div>
          <div style="margin-top:18px">
            <input type="range" class="range" id="spRange" min="40" max="140" step="5" value="${lim}" data-speed-label="spVal">
            <div class="range-row faint" style="font-size:12px"><span>40</span><span>90</span><span>140</span></div>
          </div>
          <div class="list" style="margin-top:6px">
            <div class="lrow static"><span class="lrow-ic amber">${ic('bell',20)}</span><span class="lrow-tx"><span class="lrow-t">Push notification</span><span class="lrow-s">The moment the limit is crossed</span></span><span class="switch sm on" data-toggle><span></span></span></div>
            <div class="lrow static"><span class="lrow-ic amber">${ic('mail',20)}</span><span class="lrow-tx"><span class="lrow-t">Daily summary</span><span class="lrow-s">A recap of every over-limit moment</span></span><span class="switch sm" data-toggle><span></span></span></div>
          </div>
          <div class="sec-h"><span class="t-eyebrow">Recent over-limit</span></div>
          <div class="card" style="padding:4px 16px">
            <div class="evt"><span class="evt-ic warn">${ic('gauge',16)}</span><div class="evt-tx"><div class="evt-t">Reached 88 mph</div><div class="evt-s">Lekki–Epe Expressway</div></div><span class="evt-time">Today 08:31</span></div>
            <div class="evt"><span class="evt-ic warn">${ic('gauge',16)}</span><div class="evt-tx"><div class="evt-t">Reached 84 mph</div><div class="evt-s">Third Mainland Bridge</div></div><span class="evt-time">Jun 11</span></div>
          </div>
          <button class="btn btn-amber btn-lg btn-block" data-nav="vehicle" data-id="${v.id}" style="margin-top:18px">${ic('check',18)} Save limit</button>
        </div>
      </div>`};
  };

  /* ---------- SHARE LIVE LOCATION ---------- */
  S.share_loc = (ctx) => {
    const v = veh(ctx && ctx.id);
    return { bare:true, html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'vehicle', backId:v.id, title:'Share location', eyebrow:'Temporary link' })}
        <div class="screen-pad">
          <p class="t-body muted" style="font-size:13.5px; margin:0 0 16px">Send a private live link to anyone. It shows only ${v.name.replace('Daily — ','')}’s position and expires on its own — no Trackr account needed.</p>
          <label class="lbl">Link expires after</label>
          <div class="seg" style="width:100%; margin-bottom:18px"><button style="flex:1">1 hour</button><button class="on" style="flex:1">8 hours</button><button style="flex:1">24 h</button></div>
          <div class="share-link"><span class="lk">trackr.live/s/9f2a-${v.plate.slice(0,3).toLowerCase()}</span><button class="cp" id="copyLink">${ic('link',15)} Copy</button></div>
          <button class="btn btn-amber btn-lg btn-block" style="margin-top:14px" id="genLink">${ic('share',18)} Create new link</button>
          <div class="sec-h"><span class="t-eyebrow">Active shares</span></div>
          <div class="share-active"><span class="sa-ic">${ic('link',18)}</span><div style="flex:1"><div class="t-h" style="font-size:14px">Shared with “Dad”</div><div class="t-body faint" style="font-size:12px">Expires in 6 h 12 m · viewed 3×</div></div><button class="btn btn-soft btn-sm">Stop</button></div>
          <div class="note">${ic('shield',16)} You can revoke any link instantly. Recipients never see your other vehicles or history.</div>
        </div>
      </div>`};
  };

  /* ---------- HEALTH / DIAGNOSTICS ---------- */
  S.health = (ctx) => {
    const v = veh(ctx && ctx.id);
    const dev = v.device || {};
    const fuelLabel = v.battery != null ? 'Battery' : 'Fuel';
    const fuelVal = v.battery != null ? v.battery : v.fuel;
    const fuelColor = fuelVal > 50 ? 'var(--safe)' : fuelVal > 20 ? 'var(--amber-500)' : 'var(--ember)';
    return { bare:true, html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'vehicle', backId:v.id, title:'Health', eyebrow:'Vehicle & device' })}
        <div class="screen-pad">
          <div class="gauge-grid">
            <div class="gcard"><div class="gk">${ic('fuel',14)} ${fuelLabel}</div><div class="gv">${fuelVal}<small>%</small></div><div class="gbar"><span style="width:${fuelVal}%; background:${fuelColor}"></span></div></div>
            <div class="gcard"><div class="gk">${ic('chip',14)} Tracker battery</div><div class="gv">${dev.battery||88}<small>%</small></div><div class="gbar"><span style="width:${dev.battery||88}%; background:var(--safe)"></span></div></div>
          </div>
          <div class="list" style="margin-top:14px">
            <div class="lrow static"><span class="lrow-ic safe">${ic('signal',20)}</span><span class="lrow-tx"><span class="lrow-t">Signal</span><span class="lrow-s">${dev.sim||'MTN · ●●● 0192'}</span></span><span class="lrow-r">${sig(dev.signal||4)}</span></div>
            <div class="lrow static"><span class="lrow-ic">${ic('chip',20)}</span><span class="lrow-tx"><span class="lrow-t">Device</span><span class="lrow-s">${dev.model||'Trackr One'} · ${dev.serial||'—'}</span></span></div>
            <div class="lrow static"><span class="lrow-ic">${ic('history',20)}</span><span class="lrow-tx"><span class="lrow-t">Last sync</span><span class="lrow-s">8 seconds ago</span></span><span class="lrow-r">live</span></div>
            <div class="lrow static"><span class="lrow-ic">${ic('settings',20)}</span><span class="lrow-tx"><span class="lrow-t">Firmware</span><span class="lrow-s">${dev.firmware||'v3.4.1'} · up to date</span></span><span class="pill is-active"><span class="dot"></span>OK</span></div>
          </div>
          <div class="sec-h"><span class="t-eyebrow">Diagnostics</span></div>
          <div class="card" style="padding:4px 16px">
            <div class="evt"><span class="evt-ic ok">${ic('check',16)}</span><div class="evt-tx"><div class="evt-t">Engine & electronics nominal</div><div class="evt-s">No fault codes</div></div></div>
            <div class="evt"><span class="evt-ic ok">${ic('check',16)}</span><div class="evt-tx"><div class="evt-t">GPS antenna healthy</div><div class="evt-s">Lock acquired in 3 s</div></div></div>
            <div class="evt"><span class="evt-ic info">${ic('cal',16)}</span><div class="evt-tx"><div class="evt-t">Service due in 1,200 mi</div><div class="evt-s">Recommended oil change</div></div></div>
          </div>
        </div>
      </div>`};
  };

})();
