/* Trackr — detailed, legible map (overrides the abstract S.map) */
(function () {
  const ic = window.ic, UI = window.UI, D = window.DATA;
  const S = window.SCREENS;

  /* A clear, illustrative Lagos-style map: water, parks, named
     districts, labelled roads — built for legibility. */
  function mapArt() {
    return `<svg class="pmap-svg" viewBox="0 0 368 760" preserveAspectRatio="xMidYMid slice">
      <rect width="368" height="760" fill="var(--m-land)"/>

      <!-- lagoon / water -->
      <path d="M-10 250 C 70 230 120 290 200 280 C 280 270 330 300 378 285 L 378 360 C 320 372 270 345 200 358 C 120 372 60 340 -10 360 Z" fill="var(--m-water)"/>
      <path d="M-10 690 C 90 660 180 700 280 672 C 320 661 360 668 378 660 L 378 770 L -10 770 Z" fill="var(--m-water)"/>
      <path d="M-10 250 C 70 230 120 290 200 280 C 280 270 330 300 378 285" fill="none" stroke="var(--m-water-line)" stroke-width="1.5" opacity=".6"/>

      <!-- mainland / island blocks (subtle) -->
      <path d="M-10 -10 H378 V250 C 300 268 250 232 180 250 C 110 268 60 240 -10 256 Z" fill="var(--m-land2)"/>
      <path d="M-10 362 C 70 344 130 372 210 358 C 290 344 340 366 378 358 V690 C 280 700 190 662 90 690 C 50 701 10 696 -10 700 Z" fill="var(--m-land2)"/>

      <!-- parks -->
      <rect x="206" y="470" width="86" height="58" rx="12" fill="var(--m-park)"/>
      <rect x="44" y="430" width="62" height="46" rx="10" fill="var(--m-park)"/>

      <!-- roads: casing + center line -->
      <g fill="none" stroke="var(--m-road)" stroke-width="13" stroke-linecap="round">
        <path d="M-10 150 H 130 C 180 150 190 165 190 200 L 190 760"/>
        <path d="M150 120 L 110 330"/>
        <path d="M-20 430 C 120 420 240 470 400 455"/>
        <path d="M40 560 C 150 540 250 590 400 570"/>
        <path d="M70 250 L 70 760"/>
        <path d="M290 360 L 300 760"/>
      </g>
      <g fill="none" stroke="var(--m-road-line)" stroke-width="2" stroke-linecap="round" stroke-dasharray="2 7" opacity=".8">
        <path d="M-10 150 H 130 C 180 150 190 165 190 200 L 190 760"/>
        <path d="M150 120 L 110 330"/>
        <path d="M-20 430 C 120 420 240 470 400 455"/>
        <path d="M40 560 C 150 540 250 590 400 570"/>
      </g>

      <!-- district names -->
      <g fill="var(--m-district)" font-weight="700" letter-spacing="1.5">
        <text x="48" y="80" font-size="16">YABA</text>
        <text x="232" y="92" font-size="13" opacity=".85">EBUTE-METTA</text>
        <text x="40" y="408" font-size="16">IKOYI</text>
        <text x="150" y="500" font-size="16">VICTORIA IS.</text>
        <text x="250" y="640" font-size="16">LEKKI</text>
      </g>
      <!-- road labels -->
      <g fill="var(--m-label)" font-weight="600" font-size="9.5">
        <text x="118" y="225" transform="rotate(72 118 225)">3RD MAINLAND BR.</text>
        <text x="206" y="445" font-size="10"> AHMADU BELLO WAY</text>
        <text x="120" y="585" font-size="10">LEKKI–EPE EXPWY</text>
        <text x="76" y="320" transform="rotate(90 76 320)" font-size="9">AWOLOWO RD</text>
      </g>
    </svg>`;
  }
  window.MAPART = mapArt;

  function distFromYou(v) {
    // playful pseudo-distance based on marker offset
    const dx = v.mapX - 50, dy = v.mapY - 50;
    const d = Math.sqrt(dx*dx + dy*dy) / 9;
    return (d).toFixed(1) + ' mi';
  }

  function marker(v) {
    const stolen = v.status === 'stolen';
    const speed = v.status === 'active' ? `<span class="speedbadge">${v.speed}</span>` : '';
    return `<button class="pmap-veh ${stolen?'is-stolen':''}" data-locate="${v.id}" style="--mc:${v.color}; left:${v.mapX}%; top:${v.mapY}%">
      <span class="pin">${speed}${ic(stolen?'alert':'car',22)}</span>
      <span class="tag"><span class="tdot"></span>${v.name.replace('Daily — ','')}</span>
    </button>`;
  }

  S.map = () => {
    const markers = D.vehicles.map(marker).join('');
    const rows = D.vehicles.map(v => {
      const stolen = v.status==='stolen';
      return `<div class="vrow">
        <span class="vrow-ic" style="background:${v.color}">${ic(stolen?'alert':'car',20)}</span>
        <div class="vrow-tx">
          <div class="vrow-t"><span class="vdot" style="background:${v.color}"></span>${v.name}</div>
          <div class="vrow-s">${ic('pin',13)} ${v.addr}</div>
        </div>
        <div class="vrow-go">
          <span class="vrow-dist">${stolen?'live':distFromYou(v)}</span>
          <button class="vrow-btn" data-locate="${v.id}">${ic('target',14)} Locate</button>
        </div>
      </div>`;
    }).join('');

    return { tab:'map', bare:true, html:`
      <div class="pmap" id="pmap">
        <div class="pmap-world" id="pmapWorld">
          ${mapArt()}
          ${markers}
          <div class="pmap-you" style="left:50%; top:46%">
            <span class="cone"></span><span class="halo"></span><span class="dot"></span>
            <span class="ulabel">You are here</span>
          </div>
        </div>

        <div class="pmap-top">
          <button class="pmap-search" data-nav="asearch">${ic('search',19)} Search a plate, place or vehicle</button>
        </div>

        <div class="pmap-legend">
          <div class="lh">Map key</div>
          <div class="lrow2"><span class="lsw" style="background:#3E7BFA"></span>You</div>
          <div class="lrow2"><span class="lsw" style="background:#2FB37A"></span>Moving</div>
          <div class="lrow2"><span class="lsw" style="background:#A6A6AC"></span>Parked</div>
          <div class="lrow2"><span class="lsw" style="background:#E0371C"></span>Stolen</div>
        </div>

        <div class="pmap-ctrl">
          <button class="pmap-rbtn locate" id="locateMe" title="Find my location">${ic('target',24)}</button>
          <div class="pmap-zoom">
            <button data-zoom="in" title="Zoom in">${ic('plus',22)}</button>
            <button data-zoom="out" title="Zoom out">${ic('minus',22)}</button>
          </div>
          <button class="pmap-rbtn" data-nav="alerts" title="Layers">${ic('layers',22)}</button>
        </div>

        <div class="pmap-sheet" id="pmapSheet">
          <div class="grab"></div>
          <div class="pmap-sheet-h"><div class="t-h">Your vehicles</div><span class="cnt">${D.vehicles.length} on map · tap Locate to centre</span></div>
          ${rows}
        </div>
      </div>`};
  };
})();
