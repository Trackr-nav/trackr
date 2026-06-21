/* Trackr — shared screen chrome helpers */
window.UI = (function () {
  const ic = window.ic;

  function statusbar() {
    return `<div class="statusbar">
      <span class="sb-time t-mono">9:41</span>
      <span class="sb-right">
        <svg width="17" height="11" viewBox="0 0 17 11" fill="currentColor"><rect x="0" y="6" width="3" height="5" rx="1"/><rect x="4.5" y="4" width="3" height="7" rx="1"/><rect x="9" y="2" width="3" height="9" rx="1"/><rect x="13.5" y="0" width="3" height="11" rx="1"/></svg>
        <svg width="16" height="11" viewBox="0 0 16 12" fill="currentColor"><path d="M8 2.5c2.1 0 4 .8 5.4 2.1l1.2-1.3A9.3 9.3 0 0 0 8 .8 9.3 9.3 0 0 0 1.4 3.3l1.2 1.3A7.7 7.7 0 0 1 8 2.5Zm0 3.2c1.2 0 2.3.45 3.1 1.2l1.2-1.3A6 6 0 0 0 8 3.2a6 6 0 0 0-4.3 2.4l1.2 1.3A4.4 4.4 0 0 1 8 5.7Zm0 3.1 1.9-2.1a3 3 0 0 0-3.8 0L8 8.8Z"/></svg>
        <span class="sb-batt"><span class="sb-batt-fill"></span></span>
      </span>
    </div>`;
  }

  // top bar with optional back, large title, optional right action(s)
  function header(o) {
    o = o || {};
    const back = o.back ? `<button class="hb-back" data-nav="${o.back}"${o.backId?` data-id="${o.backId}"`:''}>${ic('arrowL',22)}</button>` : '';
    const right = o.right || '';
    const eyebrow = o.eyebrow ? `<div class="t-eyebrow" style="margin-bottom:6px">${o.eyebrow}</div>` : '';
    const sub = o.sub ? `<div class="t-body muted" style="margin-top:5px;font-size:14px">${o.sub}</div>` : '';
    const compact = o.compact ? ' hd-compact' : '';
    return `<div class="hd${compact}">
      <div class="hd-bar">${back}<div class="hd-actions">${right}</div></div>
      ${o.title ? `<div class="hd-titlewrap">${eyebrow}<h1 class="t-display hd-title">${o.title}</h1>${sub}</div>` : ''}
    </div>`;
  }

  function actionBtn(icon, nav, attrs) {
    return `<button class="iconbtn" ${nav ? `data-nav="${nav}"` : ''} ${attrs||''}>${ic(icon,20)}</button>`;
  }

  const TABS = [
    { id:'fleet', icon:'fleet', label:'Fleet' },
    { id:'map',   icon:'map',   label:'Map' },
    { id:'alerts',icon:'radar', label:'Network', center:true },
    { id:'stats', icon:'stats', label:'Stats' },
    { id:'profile',icon:'user', label:'Me' },
  ];
  function tabbar(active) {
    const items = TABS.map(t => {
      if (t.center) {
        return `<button class="tab tab-center ${active===t.id?'on':''}" data-nav="${t.id}">
          <span class="tab-orb">${ic(t.icon,24)}</span>
          <span class="tab-lbl">${t.label}</span>
        </button>`;
      }
      return `<button class="tab ${active===t.id?'on':''}" data-nav="${t.id}">
        ${ic(t.icon,23)}<span class="tab-lbl">${t.label}</span>
      </button>`;
    }).join('');
    return `<nav class="tabbar">${items}</nav>`;
  }

  function vehDot(status) {
    const m = { active:'is-active', parked:'is-parked', stolen:'is-alert', alert:'is-alert' };
    const lbl = { active:'Active', parked:'Parked', stolen:'Stolen', alert:'Alert' };
    return `<span class="pill ${m[status]||''}"><span class="dot"></span>${lbl[status]||status}</span>`;
  }

  // map backdrop (abstract, on-brand — grid + routes, not a real map)
  function mapBg(opts) {
    opts = opts || {};
    return `<div class="mapbg ${opts.cls||''}">
      <svg class="mapbg-grid" preserveAspectRatio="xMidYMid slice" viewBox="0 0 390 700">
        <defs>
          <pattern id="mg" width="46" height="46" patternUnits="userSpaceOnUse">
            <path d="M46 0H0V46" fill="none" stroke="var(--map-line)" stroke-width="1"/>
          </pattern>
        </defs>
        <rect width="390" height="700" fill="url(#mg)"/>
        <path d="M-20 180 L160 180 L160 360 L420 360" fill="none" stroke="var(--map-road)" stroke-width="10" stroke-linecap="round"/>
        <path d="M70 -20 L70 300 L300 300 L300 720" fill="none" stroke="var(--map-road)" stroke-width="10" stroke-linecap="round"/>
        <path d="M-20 520 L240 520 L240 240 L420 240" fill="none" stroke="var(--map-road)" stroke-width="7" stroke-linecap="round" opacity="0.7"/>
      </svg>
      ${opts.inner||''}
    </div>`;
  }

  return { statusbar, header, actionBtn, tabbar, vehDot, mapBg, ic };
})();
