/* Trackr — settings (hub + every page, fully built out) */
(function () {
  const ic = window.ic, UI = window.UI, D = window.DATA;
  const S = window.SCREENS;
  const U = D.user;

  const row = (o) => `<button class="lrow ${o.cls||''}" ${o.nav?`data-nav="${o.nav}"`:''} ${o.static?'':''}>
    <span class="lrow-ic ${o.tone||''}">${ic(o.ic,20)}</span>
    <span class="lrow-tx"><span class="lrow-t">${o.t}</span>${o.s?`<span class="lrow-s">${o.s}</span>`:''}</span>
    ${o.val?`<span class="lrow-r">${o.val}</span>`:''}
    ${o.toggle!=null?`<span class="switch sm ${o.toggle?'on':''}" data-toggle><span></span></span>`:(o.chev!==false?`<span class="lrow-chev">${ic('chevR',18)}</span>`:'')}
  </button>`;
  const staticRow = (o)=>row(Object.assign({},o,{}));

  /* ---------- SETTINGS HUB ---------- */
  S.settings = () => ({ html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ back:'profile', title:'Settings', compact:true })}
      <div class="screen-pad">
        <div class="card set-prof">
          <span class="av">${U.initials}</span>
          <div style="flex:1"><div class="t-title" style="font-size:17px">${U.name}</div><div class="t-body muted" style="font-size:13px">${U.email}</div></div>
          <span class="pill is-amber pl">${ic('crown',13)} Premium</span>
        </div>
        <div class="glabel">Account</div>
        <div class="list">
          ${row({ic:'user',t:'Account & profile',s:'Name, email, phone',nav:'set_account'})}
          ${row({ic:'crown',tone:'amber',t:'Subscription & billing',s:'Premium · renews '+U.renews,nav:'set_billing'})}
          ${row({ic:'chip',t:'My devices & trackers',s:'3 trackers paired',nav:'set_devices'})}
        </div>
        <div class="glabel">Preferences</div>
        <div class="list">
          ${row({ic:'bell',t:'Notifications & alerts',s:'Radius, sound, quiet hours',nav:'set_notif'})}
          ${row({ic:'shield',t:'Privacy & data',s:'Sharing, export, deletion',nav:'set_privacy'})}
          ${row({ic:'lock',t:'Security',s:'PIN, biometrics, 2FA',nav:'set_security'})}
          ${row({ic:'sun',t:'Appearance',s:'Theme, units, language',nav:'set_appearance'})}
        </div>
        <div class="glabel">Support</div>
        <div class="list">
          ${row({ic:'headset',t:'Help, safety & legal',s:'Support, emergency, terms',nav:'set_help'})}
        </div>
        <button class="btn btn-ghost btn-block" data-nav="splash" style="margin-top:16px;color:var(--ember)">${ic('logout',18)} Sign out</button>
        <div class="t-body faint" style="text-align:center;font-size:11.5px;margin-top:14px">Trackr v3.4.1 · Lagos, NG</div>
      </div>
    </div>`});

  /* ---------- ACCOUNT & PROFILE ---------- */
  S.set_account = () => ({ html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ back:'settings', title:'Account', compact:true })}
      <div class="screen-pad">
        <div style="display:flex;flex-direction:column;align-items:center;gap:12px;margin:8px 0 22px">
          <div class="prof-av" style="width:84px;height:84px;font-size:28px">${U.initials}<span class="prof-ring"></span></div>
          <button class="btn btn-soft btn-sm">${ic('camera',16)} Change photo</button>
        </div>
        <label class="lbl">Full name</label>
        <div class="field-ic">${ic('user',18)}<input class="field" value="${U.name}"></div>
        <label class="lbl" style="margin-top:14px">Email</label>
        <div class="field-ic">${ic('mail',18)}<input class="field" value="${U.email}"></div>
        <label class="lbl" style="margin-top:14px">Phone</label>
        <div class="field-ic">${ic('phone',18)}<input class="field" value="${U.phone}"></div>
        <label class="lbl" style="margin-top:14px">City</label>
        <div class="field-ic">${ic('pin',18)}<input class="field" value="${U.city}, Nigeria"></div>
        <button class="btn btn-amber btn-lg btn-block" style="margin-top:20px">${ic('check',18)} Save changes</button>
        <div class="list" style="margin-top:16px">
          ${row({ic:'lock',t:'Change password',nav:'set_security'})}
          ${row({ic:'trash',tone:'danger',t:'Delete account',cls:'danger',s:'Permanently remove your data',nav:'set_privacy'})}
        </div>
      </div>
    </div>`});

  /* ---------- SUBSCRIPTION & BILLING ---------- */
  S.set_billing = () => ({ html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ back:'settings', title:'Subscription', compact:true })}
      <div class="screen-pad">
        <div class="plan-card">
          <div class="pc-top"><span class="pc-name">${ic('crown',22)} Premium</span><span class="pill is-active"><span class="dot"></span>Active</span></div>
          <div class="pc-price">₦14,400<small>/year</small></div>
          <div class="pc-renew">Renews ${U.renews} · ₦1,200/mo billed annually</div>
        </div>
        <div class="note safe" style="margin-top:14px">${ic('shield',16)} Premium covers <b>live tracking, geofencing, immobilizer & trip history</b> across all your trackers.</div>
        <div class="glabel">Payment method</div>
        <div class="list">
          <div class="lrow static pay-card"><span class="pay-brand">VISA</span><span class="lrow-tx"><span class="lrow-t">•••• •••• •••• 4420</span><span class="lrow-s">Expires 09/27</span></span><span class="lrow-chev">${ic('edit',18)}</span></div>
        </div>
        <button class="btn btn-soft btn-block" style="margin-top:12px">${ic('plus',18)} Add payment method</button>
        <div class="glabel">Billing history</div>
        <div class="list">
          ${[['Apr 14, 2025','₦14,400'],['Apr 14, 2024','₦12,000']].map(i=>`
            <div class="inv-row"><span class="lrow-ic">${ic('doc',18)}</span><div class="iv-d"><div class="lrow-t" style="font-size:14px">Trackr Premium</div><div class="lrow-s">${i[0]}</div></div><span class="iv-amt">${i[1]}</span><span class="iv-dl">${ic('download',18)}</span></div>`).join('')}
        </div>
        <button class="btn btn-ghost btn-block" style="margin-top:16px;color:var(--text-2)">Cancel subscription</button>
      </div>
    </div>`});

  /* ---------- MY DEVICES / TRACKERS ---------- */
  S.set_devices = () => {
    const withDev = D.vehicles.filter(v => v.device);
    const cards = withDev.map(v => {
      const d = v.device;
      return `<div class="dev-card linked">
        <div class="dev-top">
          <span class="dev-ill">${ic('chip',24)}</span>
          <div style="flex:1"><div class="t-h" style="font-size:15px">${d.model}</div><div class="t-body muted" style="font-size:12.5px">on ${v.name}</div></div>
          <span class="pill is-active"><span class="dot"></span>Online</span>
        </div>
        <div class="dev-grid">
          <div><div class="dk">Serial</div><div class="dv">${d.serial}</div></div>
          <div><div class="dk">SIM</div><div class="dv">${d.sim}</div></div>
          <div><div class="dk">Firmware</div><div class="dv">${d.firmware}</div></div>
          <div><div class="dk">Installed</div><div class="dv">${d.installed}</div></div>
        </div>
      </div>`;
    }).join('');
    return { html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'settings', title:'My devices', eyebrow:'Paired trackers', compact:true })}
        <div class="screen-pad">
          ${cards}
          <button class="btn btn-amber btn-lg btn-block" style="margin-top:6px">${ic('qr',18)} Pair a new tracker</button>
          <div class="note" style="margin-top:14px">${ic('info',16)} Scan the QR code on your Trackr device, or enter its serial number to add it to your fleet.</div>
        </div>
      </div>`};
  };

  /* ---------- NOTIFICATIONS & ALERTS ---------- */
  S.set_notif = () => ({ html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ back:'settings', title:'Notifications', compact:true })}
      <div class="screen-pad">
        <div class="glabel">Flare network alerts</div>
        <div class="card" style="padding:16px">
          <div class="range-row"><span class="t-h" style="font-size:14px">Alert radius</span><span class="range-val" id="radVal" style="font-size:22px">20<small> mi</small></span></div>
          <input type="range" class="range" id="radRange" min="5" max="50" step="5" value="20" data-mi-label="radVal">
          <div class="range-row faint" style="font-size:12px"><span>5 mi</span><span>50 mi</span></div>
        </div>
        <div class="list" style="margin-top:12px">
          ${row({ic:'broadcast',t:'Nearby stolen vehicles',s:'Guardian alerts near you',toggle:true})}
          ${row({ic:'radar',t:'Sound & vibration',s:'Play a tone for critical alerts',toggle:true})}
          ${row({ic:'moon',t:'Quiet hours',s:'10:00 PM – 6:30 AM',toggle:true})}
        </div>
        <div class="glabel">Your vehicles</div>
        <div class="list">
          ${row({ic:'fence',t:'Geofence enter / exit',toggle:true})}
          ${row({ic:'speed',t:'Speed limit exceeded',toggle:true})}
          ${row({ic:'power',t:'Engine tamper / tow',toggle:true})}
          ${row({ic:'fuel',t:'Low battery / fuel',toggle:false})}
        </div>
        <div class="glabel">Channels</div>
        <div class="list">
          ${row({ic:'bell',t:'Push',toggle:true})}
          ${row({ic:'mail',t:'Email',toggle:false})}
          ${row({ic:'phone',t:'SMS (critical only)',toggle:true})}
        </div>
      </div>
    </div>`});

  /* ---------- PRIVACY & DATA ---------- */
  S.set_privacy = () => ({ html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ back:'settings', title:'Privacy & data', compact:true })}
      <div class="screen-pad">
        <div class="note safe">${ic('shield',16)} On the network you only ever see <b>alerts — never people</b>. Your identity stays private when you report sightings.</div>
        <div class="glabel">Guardian presence</div>
        <div class="list">
          ${row({ic:'shield',t:'Guardian mode',s:'Quietly scan for stolen plates nearby',toggle:true})}
          ${row({ic:'user',t:'Anonymous sightings',s:'Hide your name when you report',toggle:true})}
        </div>
        <div class="glabel">Location</div>
        <div class="list">
          ${row({ic:'pin',t:'Background location',s:'Required for network scanning',toggle:true})}
          ${row({ic:'link',t:'Active share links',s:'1 active',nav:'share_loc'})}
        </div>
        <div class="glabel">Your data</div>
        <div class="list">
          ${row({ic:'download',t:'Export my data',s:'Trips, vehicles & account'})}
          ${row({ic:'doc',t:'Privacy policy',nav:'set_help'})}
          ${row({ic:'trash',tone:'danger',cls:'danger',t:'Delete account & data',s:'This cannot be undone'})}
        </div>
      </div>
    </div>`});

  /* ---------- SECURITY ---------- */
  S.set_security = () => ({ html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ back:'settings', title:'Security', compact:true })}
      <div class="screen-pad">
        <div class="glabel">App lock</div>
        <div class="list">
          ${row({ic:'lock',t:'App PIN',s:'4-digit · also guards the immobilizer',toggle:true})}
          ${row({ic:'finger',t:'Face / fingerprint unlock',toggle:true})}
          ${row({ic:'lock',t:'Change PIN',chev:true})}
        </div>
        <div class="glabel">Account security</div>
        <div class="list">
          ${row({ic:'shield',t:'Two-factor authentication',s:'SMS to ●●● 0192',toggle:true})}
          ${row({ic:'key',t:'Passkeys',s:'1 device',chev:true})}
          ${row({ic:'lock',t:'Change password',nav:'forgot'})}
        </div>
        <div class="glabel">Active sessions</div>
        <div class="list">
          <div class="lrow static"><span class="lrow-ic safe">${ic('phone',20)}</span><span class="lrow-tx"><span class="lrow-t">iPhone 15 · Lagos</span><span class="lrow-s">This device · active now</span></span><span class="pill is-active"><span class="dot"></span>Now</span></div>
          <div class="lrow static"><span class="lrow-ic">${ic('map',20)}</span><span class="lrow-tx"><span class="lrow-t">Chrome · Windows</span><span class="lrow-s">Lagos · 2 days ago</span></span><span class="lrow-r" style="color:var(--ember)">End</span></div>
        </div>
        <button class="btn btn-ghost btn-block" style="margin-top:16px;color:var(--ember)">${ic('logout',18)} Sign out all other devices</button>
      </div>
    </div>`});

  /* ---------- APPEARANCE ---------- */
  S.set_appearance = () => {
    const th = (window.APP && window.APP.theme) || 'dark';
    return { html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ back:'settings', title:'Appearance', compact:true })}
      <div class="screen-pad">
        <div class="glabel">Theme</div>
        <div class="theme-pick">
          <button class="tp-opt ${th==='dark'?'on':''}" data-set-theme="dark"><div class="tp-prev dark"><span class="bar a"></span><span class="bar"></span><span class="bar" style="width:70%"></span></div><div class="tp-lbl">Dark<span class="tp-check">${ic('check',13)}</span></div></button>
          <button class="tp-opt ${th==='light'?'on':''}" data-set-theme="light"><div class="tp-prev light"><span class="bar a"></span><span class="bar"></span><span class="bar" style="width:70%"></span></div><div class="tp-lbl">Light<span class="tp-check">${ic('check',13)}</span></div></button>
        </div>
        <div class="glabel">Units</div>
        <div class="seg" style="width:100%"><button class="on" style="flex:1">Miles</button><button style="flex:1">Kilometres</button></div>
        <div class="glabel">Map style</div>
        <div class="seg" style="width:100%"><button class="on" style="flex:1">Streets</button><button style="flex:1">Satellite</button><button style="flex:1">High contrast</button></div>
        <div class="glabel">Language</div>
        <div class="list">
          ${row({ic:'globe',t:'English',s:'Default',val:'EN'})}
        </div>
        <div class="glabel">Accessibility</div>
        <div class="list">
          ${row({ic:'ruler',t:'Larger text & markers',s:'Easier to read on the map',toggle:true})}
          ${row({ic:'eye',t:'Reduce motion',toggle:false})}
        </div>
      </div>
    </div>`}; };

  /* ---------- HELP, SAFETY & LEGAL ---------- */
  S.set_help = () => ({ html:`
    <div class="screen-scroll noscroll">
      ${UI.header({ back:'settings', title:'Help & safety', compact:true })}
      <div class="screen-pad">
        <div class="card" style="display:flex;align-items:center;gap:13px;padding:16px;background:var(--ember-soft);border-color:rgba(224,55,28,.3)">
          <span class="lrow-ic danger">${ic('phone',20)}</span>
          <div style="flex:1"><div class="t-h" style="font-size:15px">Emergency</div><div class="t-body muted" style="font-size:12.5px">Call local services — 112</div></div>
          <button class="btn btn-danger btn-sm">Call 112</button>
        </div>
        <div class="glabel">Get help</div>
        <div class="list">
          ${row({ic:'headset',t:'Contact support',s:'Avg reply under 2 h'})}
          ${row({ic:'info',t:'Help centre & FAQs'})}
          ${row({ic:'alert',t:'Report a problem'})}
          ${row({ic:'star',t:'Rate Trackr'})}
        </div>
        <div class="glabel">Legal</div>
        <div class="list">
          ${row({ic:'doc',t:'Terms of service'})}
          ${row({ic:'shield',t:'Privacy policy'})}
          ${row({ic:'doc',t:'Open-source licenses'})}
        </div>
        <div class="t-body faint" style="text-align:center;font-size:11.5px;margin-top:18px">Trackr v3.4.1 (build 3411)<br>Made in Lagos · © 2026 Trackr Inc.</div>
      </div>
    </div>`});

})();
