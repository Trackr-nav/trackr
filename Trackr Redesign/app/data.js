/* Trackr mock data */
window.DATA = {
  user: {
    name: 'Emmanuel A.', handle: '@emmanuel', plan: 'premium', city: 'Lagos', joined: '2024',
    guardian: true, email: 'emmanuel@email.com', phone: '+234 803 555 0192',
    initials: 'EA', renews: 'Apr 14, 2026',
  },

  vehicles: [
    { id:'v1', name:'Daily — Corolla', make:'Toyota', model:'Corolla', year:'2021', plate:'LSR-482-KJ',
      vin:'2T1BURHE0JC014823', status:'active', speed:38, battery:null, fuel:64, distance:128,
      addr:'Admiralty Way, Lekki', color:'#2FB37A', updated:'now',
      tracker:true, mapX:62, mapY:54, heading:18, speedLimit:80, geofences:2,
      device:{ model:'Trackr One', serial:'TRK-1A-22910', sim:'MTN · ●●● 0192', signal:4, battery:88, firmware:'v3.4.1', installed:'Jan 2024' } },

    { id:'v2', name:'Mom’s SUV', make:'Hyundai', model:'Santa Fe', year:'2020', plate:'ABC-119-LA',
      vin:'5NMS3CAD7LH219004', status:'parked', speed:0, battery:null, fuel:80, distance:342,
      addr:'Home — Ikoyi', color:'#3E7BFA', updated:'12m ago',
      tracker:true, mapX:30, mapY:34, heading:0, speedLimit:100, geofences:1,
      device:{ model:'Trackr One', serial:'TRK-1A-31755', sim:'Airtel · ●●● 7741', signal:3, battery:62, firmware:'v3.4.1', installed:'Mar 2024' } },

    { id:'v3', name:'Work Van', make:'Ford', model:'Transit', year:'2019', plate:'KRD-770-AB',
      vin:'1FTBW2CM4KKA18820', status:'active', speed:54, battery:null, fuel:41, distance:1290,
      addr:'Third Mainland Bridge', color:'#2FB37A', updated:'now',
      tracker:false, mapX:48, mapY:18, heading:200, speedLimit:null, geofences:0, device:null },

    { id:'v4', name:'Tesla Model 3', make:'Tesla', model:'Model 3', year:'2023', plate:'EVX-001-NG',
      vin:'5YJ3E1EA7PF441920', status:'stolen', speed:71, battery:48, fuel:null, distance:54,
      addr:'Reported — last seen Yaba', color:'#E0371C', updated:'4m ago',
      tracker:true, mapX:40, mapY:72, heading:350, speedLimit:120, geofences:0,
      device:{ model:'Trackr Pro', serial:'TRK-2P-88401', sim:'MTN · ●●● 4420', signal:2, battery:48, firmware:'v3.4.1', installed:'Sep 2023' } },
  ],

  // geofence zones
  geofences: [
    { id:'g1', name:'Home', kind:'home', vehicle:'v2', vehName:'Mom’s SUV', radius:300, on:{enter:true, exit:true}, active:true, addr:'Ikoyi Crescent' },
    { id:'g2', name:'School run', kind:'school', vehicle:'v1', vehName:'Daily — Corolla', radius:500, on:{enter:true, exit:false}, active:true, addr:'Corona School, Lekki' },
    { id:'g3', name:'Office', kind:'work', vehicle:'v1', vehName:'Daily — Corolla', radius:250, on:{enter:false, exit:true}, active:false, addr:'Admiralty Way' },
  ],

  // trip history (most recent first), per active vehicle
  trips: [
    { id:'t1', veh:'v1', vehName:'Daily — Corolla', date:'Today', start:'08:12', end:'08:47', from:'Home — Ikoyi', to:'Office — Lekki', dist:14.2, dur:'35 min', top:64, avg:31, score:92, events:['1 hard brake'] },
    { id:'t2', veh:'v1', vehName:'Daily — Corolla', date:'Yesterday', start:'18:30', end:'19:14', from:'Office — Lekki', to:'Home — Ikoyi', dist:15.8, dur:'44 min', top:58, avg:24, score:88, events:[] },
    { id:'t3', veh:'v3', vehName:'Work Van', date:'Yesterday', start:'09:05', end:'10:41', from:'Apapa Depot', to:'Victoria Island', dist:28.4, dur:'1 h 36 m', top:71, avg:22, score:74, events:['2 speeding', '1 hard brake'] },
    { id:'t4', veh:'v1', vehName:'Daily — Corolla', date:'Jun 11', start:'12:20', end:'12:58', from:'Lekki Phase 1', to:'Ikeja City Mall', dist:21.0, dur:'38 min', top:66, avg:34, score:90, events:[] },
  ],

  // community amber-alert feed
  network: [
    { id:'a1', plate:'EVX-001-NG', vehicle:'White Tesla Model 3', dist:'0.4 mi', dir:'heading north',
      time:'4 min ago', sightings:3, reward:'₦500,000', critical:true },
    { id:'a2', plate:'GGE-204-KW', vehicle:'Black Mercedes GLE', dist:'2.1 mi', dir:'last seen Surulere',
      time:'38 min ago', sightings:1, reward:'₦250,000', critical:false },
    { id:'a3', plate:'MUS-918-LA', vehicle:'Silver Honda Accord', dist:'5.6 mi', dir:'recovered',
      time:'2 h ago', sightings:7, reward:'—', critical:false, recovered:true },
  ],

  stats: {
    distanceWeek: 412, trips: 28, activeNow: 2, guardians: 1840,
    spark: [22,28,19,34,41,30,52,38,44,61,49,58],
    recovery: 92,
  },
};
