/* Trackr product site — mounts real app screens + page content */
(function () {
  const ic = window.ic, UI = window.UI, wordmark = window.wordmark, markSVG = window.markSVG;

  /* ---- mount a real app screen into each .mk-device ---- */
  function mountScreen(host, id) {
    const def = window.SCREENS[id];
    if (!def) return;
    const res = def({ id: id === 'incoming' ? undefined : (id === 'fleet' ? undefined : undefined) });
    const screen = document.createElement('div');
    screen.className = 'mk-screen';
    screen.setAttribute('data-theme', 'dark');
    screen.innerHTML = '<div class="mk-island"></div>'
      + UI.statusbar()
      + res.html
      + (res.tab ? UI.tabbar(res.tab) : '');
    host.appendChild(screen);
    // neutralize interactive nav inside marketing mockups
    screen.querySelectorAll('[data-nav]').forEach(el => el.removeAttribute('data-nav'));
  }
  document.querySelectorAll('.mk-device').forEach(d => mountScreen(d, d.getAttribute('data-screen')));

  /* ---- brand bits ---- */
  const brand = (size) => markSVG(size) + wordmark(size === 30 ? 17 : 18);
  document.getElementById('navBrand').innerHTML = markSVG(30) + wordmark(17);
  document.getElementById('footBrand').innerHTML = `<span class="wordmark" style="font-size:20px">${wordmark(20).replace(/^<span[^>]*>|<\/span>$/g,'')}</span>`;
  document.getElementById('footBrand').innerHTML = markSVG(28) + wordmark(18);
  document.getElementById('viglaMark').innerHTML = `<svg viewBox="0 0 100 110" width="100%" height="100%"><circle cx="50" cy="20" r="15" fill="none" stroke="#C2882F" stroke-width="1.3" opacity="0.4"/><circle cx="50" cy="20" r="7.5" fill="#C2882F"/><path d="M34 38 L66 38" stroke="currentColor" stroke-width="3" stroke-linecap="round"/><path d="M40 38 L43 92 L57 92 L60 38" fill="none" stroke="currentColor" stroke-width="3" stroke-linejoin="round"/><rect x="46.2" y="52" width="7.6" height="11" rx="3.8" fill="currentColor"/><path d="M24 92 L76 92" stroke="currentColor" stroke-width="3" stroke-linecap="round"/></svg>`;

  /* ---- hero trust items ---- */
  const check = ic('check', 16);
  document.getElementById('t1').innerHTML = check + ' Free forever';
  document.getElementById('t2').innerHTML = check + ' No tracker to install';
  document.getElementById('t3').innerHTML = check + ' You stay anonymous';

  /* ---- logo strip ---- */
  const pills = [['car','Daily drivers'],['fleet','Small fleets'],['shield','Families'],['route','Ride-hail &amp; logistics'],['pin','Dealerships']];
  document.getElementById('logoRow').innerHTML = pills.map(p => `<span class="logo-pill">${ic(p[0],16)} ${p[1]}</span>`).join('');

  /* ---- flare steps ---- */
  const steps = [
    ['01','alert','var(--ember)','rgba(224,55,28,.14)','Send up a Flare','Report your vehicle stolen in two taps. It broadcasts to every guardian near its last known location.'],
    ['02','broadcast','var(--accent)','var(--accent-soft)','The city scans','Phones nearby quietly watch for the plate. No effort, no cameras — just thousands of eyes already on the road.'],
    ['03','check','var(--safe)','var(--safe-soft)','Recovered','A guardian spots it, you get a live location, authorities are notified. 92% of flares resolve within 48 hours.'],
  ];
  document.getElementById('flareSteps').innerHTML = steps.map(s => `
    <div class="flare-step sr">
      <div class="step-n">${s[0]}</div>
      <div class="step-ic" style="background:${s[3]};color:${s[2]}">${ic(s[1],24)}</div>
      <h3>${s[4]}</h3>
      <p>${s[5]}</p>
      <span class="connector">${ic('chevR',22)}</span>
    </div>`).join('');

  /* ---- feature lists ---- */
  const FL = (items) => items.map(t => `<div class="fl">${ic('check',18)}<span>${t}</span></div>`).join('');
  document.getElementById('fl1').innerHTML = FL(['Live status: active, parked or flagged','Fuel, battery, speed &amp; trip totals','Works for one car or a whole fleet']);
  document.getElementById('fl2').innerHTML = FL(['Automatic plate scanning in the background','Anonymous sightings sent to the owner','Optional rewards for recovery']);
  document.getElementById('fl3').innerHTML = FL(['Real-time location, refreshed live','Replay any trip &amp; set geofences','Weekly distance &amp; guardian impact']);

  /* ---- privacy cards ---- */
  const priv = [
    ['eye','Vehicles, never people','Guardians only ever see flagged plates and locations — never each other, never your identity.'],
    ['lock','Anonymous by default','When you report a sighting, your location is shared once, anonymously, then forgotten.'],
    ['shield','You hold the keys','Your vehicles, trips and data are yours. Leave the network any time and it all goes with you.'],
  ];
  document.getElementById('privacyGrid').innerHTML = priv.map(p => `
    <div class="privacy-card">
      <div class="pic">${ic(p[0],22)}</div>
      <h4>${p[1]}</h4>
      <p>${p[2]}</p>
    </div>`).join('');

  /* ---- pricing ---- */
  document.getElementById('pcGuardian').innerHTML = `${ic('shield',20)} Guardian`;
  document.getElementById('pcPremium').innerHTML = `${markSVG(22)} Premium`;
  const pf = (t, off) => `<div class="pf ${off?'off':''}">${ic(off?'x':'check',18)}<span>${t}</span></div>`;
  document.getElementById('freeFeats').innerHTML =
    pf('Join the Flare Network') + pf('Report &amp; recover stolen vehicles') + pf('Send &amp; receive sightings') + pf('Public plate lookup') + pf('Live tracking &amp; history', true) + pf('Analytics &amp; geofences', true);
  document.getElementById('premFeats').innerHTML =
    pf('Everything in Guardian') + pf('Real-time live location') + pf('Full route history &amp; geofences') + pf('Driving analytics &amp; insights') + pf('Priority Flare broadcast');

  /* ---- faq ---- */
  const faqs = [
    ['Do I need to install a tracker in my car?','No. Trackr works from your phone and the community network — no hardware, no wiring, no subscription to a device. Premium adds live GPS for vehicles that support it.'],
    ['How does a Flare actually find my car?','When you report a vehicle stolen, every Trackr phone near its last location quietly watches for the plate. The moment one passes it, you get an anonymous, time-stamped location.'],
    ['Is it safe for the person who spots a stolen car?','Yes. Guardians are told never to approach — they just confirm a sighting in one tap. The location goes to the owner and authorities; the guardian stays completely anonymous.'],
    ['What does it cost?','Becoming a Guardian and protecting the network is free, forever. Premium (live tracking, history, analytics) will have pricing announced at launch — early Guardians get founder pricing.'],
    ['Where is Trackr available?','We\u2019re launching first in Lagos, Nigeria, and growing the network city by city. Join the waitlist and we\u2019ll tell you the moment it\u2019s live near you.'],
  ];
  document.querySelector('#pricing').insertAdjacentHTML('afterend', `
    <section class="site-section" id="faq" style="padding-top:0">
      <div class="site-wrap">
        <div class="sec-head sr"><span class="sec-eyebrow">Questions</span><h2>Good to know.</h2></div>
        <div class="faq sr">${faqs.map(f=>`
          <div class="faq-item">
            <button class="faq-q">${f[0]}<span class="fic">${ic('plus',20)}</span></button>
            <div class="faq-a"><p>${f[1]}</p></div>
          </div>`).join('')}</div>
      </div>
    </section>`);
  document.querySelectorAll('.faq-item').forEach(item => {
    item.querySelector('.faq-q').addEventListener('click', () => {
      const open = item.classList.contains('open');
      document.querySelectorAll('.faq-item').forEach(i => { i.classList.remove('open'); i.querySelector('.faq-a').style.maxHeight = null; });
      if (!open) { item.classList.add('open'); const a = item.querySelector('.faq-a'); a.style.maxHeight = a.scrollHeight + 'px'; }
    });
  });

  /* ---- nav scroll ---- */
  const nav = document.getElementById('nav');
  new IntersectionObserver(([e]) => nav.classList.toggle('scrolled', !e.isIntersecting),
    { rootMargin: '-60px 0px 0px 0px' }).observe(document.getElementById('top'));

  /* ---- reveal ---- */
  const rio = new IntersectionObserver((es) => {
    es.forEach(e => { if (e.isIntersecting) { e.target.classList.add('in'); rio.unobserve(e.target); } });
  }, { threshold: 0.12 });
  document.querySelectorAll('.sr').forEach(el => rio.observe(el));
})();
