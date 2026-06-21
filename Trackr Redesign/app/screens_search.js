/* Trackr — authenticated in-app search (never logs you out) */
(function () {
  const ic = window.ic, UI = window.UI, D = window.DATA;
  const S = window.SCREENS;

  S.asearch = (ctx) => {
    const q = (ctx && ctx.q) || '';
    const fleetRows = D.vehicles.map(v => {
      const stolen = v.status==='stolen';
      return `<button class="asr-veh" data-nav="vehicle" data-id="${v.id}">
        <span class="asr-thumb ${stolen?'vt-stolen':''}" style="${stolen?'':`background:color-mix(in srgb, ${v.color} 16%, transparent); color:${v.color}`}">${ic('car',22)}</span>
        <div style="flex:1; min-width:0">
          <div class="t-h" style="font-size:14.5px">${v.name}</div>
          <div class="t-mono faint" style="font-size:12px; margin-top:2px">${v.plate} · ${v.make} ${v.model}</div>
        </div>
        ${UI.vehDot(v.status)}
      </button>`;
    }).join('');

    return { tab:'asearch', bare:true, html:`
      <div class="screen-scroll noscroll">
        ${UI.header({ back:'fleet', title:'Search', compact:true })}
        <div class="screen-pad">
          <div class="searchbar"><span style="display:grid;place-items:center;color:var(--amber-500)">${ic('search',20)}</span><input class="field searchbar-input" placeholder="Plate, VIN, vehicle or place" value="${q}"><button class="searchbar-go">${ic('chevR',20)}</button></div>
          <div class="seg" style="margin:14px 0 4px; width:100%"><button class="on" style="flex:1">My fleet</button><button style="flex:1">Plate database</button></div>

          <div class="sec-h"><span class="t-eyebrow">In your fleet</span><span class="t-body faint" style="font-size:12px">${D.vehicles.length}</span></div>
          ${fleetRows}

          <div class="sec-h"><span class="t-eyebrow">Public plate database</span></div>
          <div class="card result-card">
            <div class="result-flag">${ic('alert',16)} Flagged on the Flare Network</div>
            <div class="result-head">
              <div class="vehthumb vt-stolen">${ic('car',26)}</div>
              <div style="flex:1"><div class="t-title" style="font-size:18px">Mercedes GLE</div><div class="t-mono faint" style="font-size:12px;margin-top:3px">GGE-204-KW · 2022 · Black</div></div>
              ${UI.vehDot('stolen')}
            </div>
            <div class="result-grid">
              <div><div class="rg-l">Status</div><div class="rg-v amber">Reported stolen</div></div>
              <div><div class="rg-l">Reported</div><div class="rg-v">38 min ago</div></div>
              <div><div class="rg-l">Last seen</div><div class="rg-v">Surulere</div></div>
              <div><div class="rg-l">Sightings</div><div class="rg-v">1 guardian</div></div>
            </div>
            <div class="result-note">${ic('shield',16)} Looking this up does not sign you out — you stay in your account. If you spot it, report a sighting.</div>
            <button class="btn btn-danger btn-block" data-nav="sighting" style="margin-top:14px">${ic('pin',18)} I’ve seen this vehicle</button>
          </div>

          <div class="sec-h"><span class="t-eyebrow">Recent searches</span></div>
          <div style="display:flex; flex-wrap:wrap; gap:8px">
            <button class="recent-chip" data-nav="asearch">${ic('history',14)} EVX-001-NG</button>
            <button class="recent-chip" data-nav="asearch">${ic('history',14)} Lekki Phase 1</button>
            <button class="recent-chip" data-nav="asearch">${ic('history',14)} GGE-204-KW</button>
          </div>
        </div>
      </div>`};
  };
})();
