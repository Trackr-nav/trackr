/* Trackr — the Flare Network flow */
(function () {
  const ic = window.ic, UI = window.UI, D = window.DATA;
  const S = window.SCREENS;
  const markSVG = window.markSVG;

  /* ---------- NETWORK HUB (center tab) ---------- */
  S.alerts = () => {
    const feed = D.network.map(a => `
      <button class="alert-row ${a.critical?'is-critical':''} ${a.recovered?'is-recovered':''}" ${a.recovered?'':'data-nav="sighting"'}>
        <span class="ar-ic">${ic(a.recovered?'check':'alert',18)}</span>
        <div class="ar-main">
          <div class="ar-top"><span class="t-h" style="font-size:14px">${a.vehicle}</span><span class="t-mono ar-plate">${a.plate}</span></div>
          <div class="ar-meta">${a.recovered?`<span class="ar-rec">${ic('check',12)} Recovered · thank you</span>`:`<span>${ic('pin',12)} ${a.dist} · ${a.dir}</span>`}<span class="faint">${a.time}</span></div>
        </div>
        ${a.recovered?'':`<span class="ar-side"><span class="ar-sight">${a.sightings} ${ic('eye',12)}</span>${a.reward!=='—'?`<span class="ar-reward">${a.reward}</span>`:''}</span>`}
      </button>`).join('');
    return { tab:'alerts', html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ title:'Flare Network', compact:true, eyebrow:'Live near Lagos',
          right: UI.actionBtn('sliders') })}
        <div class="screen-pad">
          <div class="net-hero card">
            <div class="net-radar">
              <span class="nr-sweep"></span>
              <span class="nr-ring"></span><span class="nr-ring r2"></span><span class="nr-ring r3"></span>
              <span class="nr-blip b1"></span><span class="nr-blip b2"></span><span class="nr-blip b3 hot"></span>
              <span class="nr-core">${ic('radar',22)}</span>
            </div>
            <div class="net-hero-side">
              <div class="t-display nh-k">1,840</div>
              <div class="t-body muted nh-l">guardians watching<br>within 20 miles</div>
              <span class="pill is-amber" style="margin-top:10px"><span class="dot"></span>You’re active</span>
            </div>
          </div>
          <div class="net-stat3">
            <div class="tile"><div class="k" style="color:var(--ember)">2</div><div class="l">Active alerts</div></div>
            <div class="tile"><div class="k" style="color:var(--safe)">11</div><div class="l">Recovered (mo)</div></div>
            <div class="tile"><div class="k">92<span class="tile-u">%</span></div><div class="l">Found ≤48h</div></div>
          </div>
          <div class="net-feedhead"><span class="t-eyebrow">Active broadcasts</span><span class="t-body faint" style="font-size:12px">tap to report a sighting</span></div>
          <div class="alert-feed">${feed}</div>
        </div>
      </div>`};
  };

  /* ---------- REPORT STOLEN ---------- */
  S.report = () => {
    const v = D.vehicles.find(x=>x.id==='v4') || D.vehicles[0];
    return { bare:true, html:`
      <div class="screen-scroll noscroll report">
        ${UI.header({ back:'vehicle', title:'Report stolen', eyebrow:'Step 1 of 2',
          sub:'This broadcasts to every guardian near the last known location.' })}
        <div class="screen-pad">
          <div class="card rep-veh">
            <div class="vehthumb vt-stolen">${ic('car',24)}</div>
            <div style="flex:1"><div class="t-h" style="font-size:15px">${v.name}</div><div class="t-mono faint" style="font-size:12px;margin-top:2px">${v.make} ${v.model} · ${v.plate}</div></div>
            <span class="rep-edit">Change</span>
          </div>
          <label class="lbl">Last seen</label>
          <div class="field-ic">${ic('pin',18)}<input class="field" value="Yaba, Lagos — Herbert Macaulay Way"></div>
          <label class="lbl" style="margin-top:14px">When</label>
          <div class="seg" style="width:100%"><button class="on" style="flex:1">Just now</button><button style="flex:1">&lt; 1 hour</button><button style="flex:1">Earlier</button></div>
          <label class="lbl" style="margin-top:14px">Reward for recovery <span class="faint">(optional)</span></label>
          <div class="field-ic">${ic('zap',18)}<input class="field" value="₦500,000"></div>
          <label class="report-check"><span class="rc-box">${ic('check',14)}</span><span class="t-body" style="font-size:13px">I confirm this vehicle is stolen and authorities have been or will be notified.</span></label>
          <div class="rep-warn">${ic('shield',16)} False reports remove you from the network. Guardians are told never to approach.</div>
          <button class="btn report-btn btn-lg btn-block" data-nav="broadcast" style="margin-top:8px">${ic('broadcast',18)} Broadcast to 1,840 guardians</button>
        </div>
      </div>`};
  };

  /* ---------- LIVE BROADCAST ---------- */
  S.broadcast = () => ({ bare:true, html:`
    <div class="screen-pad broadcast-screen" data-theme-lock="dark">
      <div class="bc-bar"><button class="iconbtn glass" data-nav="alerts">${ic('chevD',22)}</button><span class="bc-live"><span class="bc-dot"></span>BROADCASTING</span><button class="iconbtn glass">${ic('dots',20)}</button></div>
      <div class="bc-radar">
        <span class="bcr-ring"></span><span class="bcr-ring r2"></span><span class="bcr-ring r3"></span><span class="bcr-ring r4"></span>
        <span class="bcr-sweep"></span>
        <span class="bcr-blip x1"></span><span class="bcr-blip x2"></span><span class="bcr-blip x3"></span><span class="bcr-blip x4"></span><span class="bcr-blip x5"></span>
        <span class="bcr-core">${ic('car',30)}</span>
      </div>
      <div class="bc-count"><div class="t-display bc-k">1,840</div><div class="t-body muted">guardians notified · expanding radius</div></div>
      <div class="bc-veh">${ic('alert',16)} <span class="t-mono">EVX-001-NG</span> · White Tesla Model 3</div>
      <div class="bc-ticker card">
        <div class="bct-row"><span class="bct-ic">${ic('eye',15)}</span><div style="flex:1"><b>3 sightings</b> in the last 4 minutes</div><span class="faint t-mono">live</span></div>
        <div class="bct-row"><span class="bct-ic ok">${ic('pin',15)}</span><div style="flex:1">Last ping near <b>Yaba</b>, heading north</div><span class="faint t-mono">now</span></div>
      </div>
      <div class="bc-foot">
        <button class="btn btn-soft btn-lg" data-nav="incoming">${ic('phone',18)} Preview alert</button>
        <button class="btn btn-ghost btn-lg" data-nav="recovered" style="color:var(--safe)">${ic('check',18)} Recovered</button>
      </div>
    </div>`});

  /* ---------- INCOMING ALERT (guardian receives) ---------- */
  S.incoming = () => ({ bare:true, html:`
    <div class="incoming" data-theme-lock="dark">
      <div class="inc-glow"></div>
      <div class="inc-top">
        <div class="inc-badge"><span class="inc-ping"></span>${ic('alert',16)} FLARE · 0.4 MI</div>
        <div class="t-mono inc-time">now</div>
      </div>
      <div class="inc-center">
        <div class="inc-radar"><span class="ir-ring"></span><span class="ir-ring r2"></span>${ic('car',40)}</div>
        <h1 class="t-display inc-title">Stolen vehicle<br>passing near you</h1>
        <div class="inc-plate t-mono">EVX-001-NG</div>
        <div class="t-body inc-desc">White Tesla Model 3 · heading north on your street. <b>Do not approach.</b> Just confirm if you see it.</div>
      </div>
      <div class="inc-foot">
        <button class="btn btn-amber btn-lg btn-block" data-nav="sighting">${ic('eye',18)} I can see it</button>
        <div class="inc-foot2">
          <button class="btn btn-soft" data-nav="alerts">Not nearby</button>
          <button class="btn btn-soft" data-nav="alerts">Dismiss</button>
        </div>
      </div>
    </div>`});

  /* ---------- CONFIRM SIGHTING ---------- */
  S.sighting = () => ({ bare:true, html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ back:'alerts', title:'Confirm sighting', eyebrow:'Stay safe · don’t follow',
        sub:'Your location is shared once, anonymously, with the owner & authorities.' })}
      <div class="screen-pad">
        <div class="card sight-veh"><div class="vehthumb vt-stolen">${ic('car',22)}</div><div style="flex:1"><div class="t-h" style="font-size:14px">White Tesla Model 3</div><div class="t-mono faint" style="font-size:12px">EVX-001-NG</div></div><span class="pill is-alert"><span class="dot"></span>Stolen</span></div>
        <div class="sight-map">${UI.mapBg({cls:'mapbg-sight', inner:`<div class="veh-marker sm"><span class="vm-pulse"></span>${ic('pin',18)}</div><div class="you-marker">${ic('nav',14)}<span>You</span></div>`})}<div class="sight-acc">${ic('pin',13)} Detected · Herbert Macaulay Way</div></div>
        <label class="lbl">Direction it’s heading</label>
        <div class="dir-grid">
          ${['North','East','South','West','Parked','Unsure'].map((d,i)=>`<button class="dir ${i===0?'on':''}">${d}</button>`).join('')}
        </div>
        <button class="photo-add">${ic('camera',20)} Add a photo <span class="faint">(optional, helps a lot)</span></button>
        <button class="btn btn-amber btn-lg btn-block" data-nav="sighting_done" style="margin-top:6px">${ic('check',18)} Submit sighting</button>
        <button class="btn-link" data-nav="phone-x"><span class="amber">${ic('phone',15)} Call emergency services</span></button>
      </div>
    </div>`});

  /* ---------- SIGHTING SUBMITTED ---------- */
  S.sighting_done = () => ({ bare:true, html:`
    <div class="screen-pad confirm" data-theme-lock="dark">
      <div class="cf-center">
        <div class="cf-badge"><span class="cf-ring"></span>${ic('check',46)}</div>
        <h1 class="t-display cf-title">Sighting sent</h1>
        <p class="t-body muted cf-sub">The owner and authorities now have a live location. You’ve helped — quietly and safely.</p>
        <div class="cf-stat card"><div class="cf-cell"><div class="t-display cf-k">4</div><div class="cf-l">guardians on it</div></div><div class="cf-div"></div><div class="cf-cell"><div class="t-display cf-k amber">+50</div><div class="cf-l">guardian points</div></div></div>
      </div>
      <div class="cf-foot">
        <button class="btn btn-amber btn-lg btn-block" data-nav="alerts">Back to network</button>
        <button class="btn btn-ghost btn-block" data-nav="fleet" style="margin-top:10px">Done</button>
      </div>
    </div>`});

  /* ---------- RECOVERED ---------- */
  S.recovered = () => ({ bare:true, html:`
    <div class="screen-pad confirm recovered" data-theme-lock="dark">
      <div class="cf-center">
        <div class="cf-badge ok"><span class="cf-ring ok"></span>${ic('shield',44)}</div>
        <div class="t-eyebrow" style="color:var(--safe)">Vehicle recovered</div>
        <h1 class="t-display cf-title">Your Tesla is home.</h1>
        <p class="t-body muted cf-sub">Recovered in <b style="color:var(--safe)">37 minutes</b> after 4 guardian sightings across Yaba & Surulere.</p>
        <div class="rec-line">
          <span class="rec-node ok">${ic('alert',14)}</span><span class="rec-seg"></span><span class="rec-node">${ic('eye',14)}</span><span class="rec-seg"></span><span class="rec-node">${ic('pin',14)}</span><span class="rec-seg ok"></span><span class="rec-node ok">${ic('check',14)}</span>
        </div>
        <div class="rec-thanks card">${markSVG(30)}<div class="t-body" style="font-size:13px">Send thanks to the <b>4 guardians</b> who helped. They’ll never know who you are — only that it mattered.</div></div>
      </div>
      <div class="cf-foot">
        <button class="btn btn-lg btn-block" style="background:var(--safe);color:#04140d" data-nav="alerts">${ic('share',18)} Thank the guardians</button>
        <button class="btn btn-ghost btn-block" data-nav="fleet" style="margin-top:10px">Back to fleet</button>
      </div>
    </div>`});

})();
