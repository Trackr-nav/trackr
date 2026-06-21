// Tracker feature screens:
// Locate · Geofence list · Geofence edit · Trips · Trip detail
// Kill switch · Speed limit · Share location · Health
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';
import '../providers/vehicle_provider.dart';
import '../utils/premium_design_system.dart';
import '../data/trackr_data.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_lists.dart';
import '../widgets/trackr_toast.dart';

// ── LOCATE (live position) ────────────────────────────────────────────────
class LocateScreen extends StatefulWidget {
  final String vehicleId;
  const LocateScreen({super.key, required this.vehicleId});
  @override
  State<LocateScreen> createState() => _LocateScreenState();
}

class _LocateScreenState extends State<LocateScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = TrackrData.vehicleById(widget.vehicleId);
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: Stack(
        children: [
          MapBackdrop(
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (_, __) => Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 90 + _pulse.value * 40,
                    height: 90 + _pulse.value * 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: v.statusColor.withValues(alpha: 0.12 * (1 - _pulse.value)),
                    ),
                  ),
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: v.statusColor,
                      boxShadow: [BoxShadow(color: v.statusColor.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2)],
                    ),
                    child: const Center(child: TrackrIcon('pin', size: 22, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(PremiumSpacing.lg),
              child: Row(
                children: [
                  GlassIconButton('arrowL', onTap: () => context.pop()),
                  const Spacer(),
                  StatusPill(color: v.statusColor, label: v.isActive ? 'Live' : 'Last known'),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, PremiumSpacing.xl, PremiumSpacing.xl, 40),
              decoration: BoxDecoration(
                color: PremiumColors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(PremiumRadius.xl)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(v.name, style: PremiumTextStyles.titleLarge),
                  const SizedBox(height: 4),
                  Row(children: [
                    TrackrIcon('pin', size: 15, color: PremiumColors.textMuted),
                    const SizedBox(width: 6),
                    Expanded(child: Text(v.currentAddress, style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary))),
                  ]),
                  const SizedBox(height: PremiumSpacing.lg),
                  Row(children: [
                    _mini('Speed', v.isActive ? '${v.currentSpeed} mph' : '0 mph'),
                    _mini('Updated', v.updatedLabel),
                    _mini('Fuel', '${v.chargeLevel}%'),
                  ]),
                  const SizedBox(height: PremiumSpacing.md),
                  Row(children: [
                    Expanded(child: SoftButton('Directions', icon: 'route', onTap: () {
                      TrackrToast.info(context, 'Directions coming soon.');
                    })),
                    const SizedBox(width: 10),
                    Expanded(child: PrimaryButton('Share', icon: 'share', onTap: () => context.push('/share/${v.id}'))),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mini(String label, String value) => Expanded(
    child: Column(
      children: [
        Text(value, style: PremiumTextStyles.titleSmall),
        const SizedBox(height: 2),
        Text(label, style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.textMuted)),
      ],
    ),
  );
}

// ── GEOFENCE LIST ──────────────────────────────────────────────────────────
class GeofenceScreen extends StatelessWidget {
  final String vehicleId;
  const GeofenceScreen({super.key, required this.vehicleId});


  @override
  Widget build(BuildContext context) {
    final zones = TrackrData.geofences.where((g) => g.vehicleId == vehicleId).toList();
    final v = TrackrData.vehicleById(vehicleId);
    return Scaffold(
      backgroundColor: PremiumColors.background,
      floatingActionButton: FloatingActionButton(
        backgroundColor: PremiumColors.primary,
        onPressed: () => context.push('/geofence/$vehicleId/new'),
        child: const TrackrIcon('add', size: 24, color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Geofences', eyebrow: v.name, onBack: () => context.pop()),
            Expanded(
              child: zones.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TrackrIcon('fence', size: 48, color: PremiumColors.textMuted),
                          const SizedBox(height: 12),
                          Text('No zones yet', style: PremiumTextStyles.titleMedium),
                          const SizedBox(height: 6),
                          Text('Tap + to create a safe zone', style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, 120),
                      itemCount: zones.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => _ZoneCard(zones[i], vehicleId: vehicleId),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoneCard extends StatefulWidget {
  final TrackrGeofence zone;
  final String vehicleId;
  const _ZoneCard(this.zone, {required this.vehicleId});
  @override
  State<_ZoneCard> createState() => _ZoneCardState();
}

class _ZoneCardState extends State<_ZoneCard> {
  bool _on = true;
  @override
  void initState() {
    super.initState();
    _on = widget.zone.active;
  }

  @override
  Widget build(BuildContext context) {
    final icons = {'home': 'home', 'school': 'school', 'work': 'office'};
    final ic = icons[widget.zone.kind] ?? 'pin';
    return Container(
      padding: const EdgeInsets.all(PremiumSpacing.md),
      decoration: PremiumEffects.card(radius: PremiumRadius.md),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: (_on ? PremiumColors.primary : PremiumColors.textMuted).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: TrackrIcon(ic, size: 20, color: _on ? PremiumColors.primary : PremiumColors.textMuted)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.zone.name, style: PremiumTextStyles.titleSmall),
                Text('${widget.zone.address} · ${widget.zone.radius}m · ${widget.zone.triggerLabel}',
                    style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
              ],
            ),
          ),
          GestureDetector(onTap: () => setState(() => _on = !_on), child: TrackrToggle(value: _on)),
        ],
      ),
    );
  }
}

// ── GEOFENCE EDIT ──────────────────────────────────────────────────────────
class GeofenceEditScreen extends StatefulWidget {
  final String vehicleId;
  const GeofenceEditScreen({super.key, required this.vehicleId});
  @override
  State<GeofenceEditScreen> createState() => _GeofenceEditScreenState();
}

class _GeofenceEditScreenState extends State<GeofenceEditScreen> {
  @override
  Widget build(BuildContext context) {
    final v = TrackrData.vehicleById(widget.vehicleId);
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'New zone', eyebrow: v.name, onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, PremiumSpacing.xl),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(PremiumRadius.lg),
                    child: SizedBox(height: 160, child: MapBackdrop(child: Center(
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: PremiumColors.primary, shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: PremiumColors.primary.withValues(alpha: 0.5), blurRadius: 20)],
                        ),
                        child: const Center(child: TrackrIcon('pin', size: 18, color: Colors.white)),
                      ),
                    ))),
                  ),
                  const FieldLabel('Zone name'),
                  const TrackrField(icon: 'edit', value: ''),
                  const FieldLabel('Location'),
                  const TrackrField(icon: 'pin', value: 'Search or drop a pin'),
                  const FieldLabel('Type'),
                  const SegControl(options: ['Home', 'Work', 'School', 'Custom']),
                  LabeledSlider(label: (v) => '${v.round()}m radius', initial: 300, min: 100, max: 2000),
                  const FieldLabel('Alert me when'),
                  ListGroup(children: [
                    const SettingSwitch(icon: 'arrowR', title: 'Arriving', initial: true),
                    const SettingSwitch(icon: 'arrowL', title: 'Leaving', initial: true),
                  ]),
                  const SizedBox(height: PremiumSpacing.lg),
                  PrimaryButton('Save zone', icon: 'check', onTap: () => context.pop()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── TRIPS LIST ─────────────────────────────────────────────────────────────
class TripsScreen extends StatelessWidget {
  final String vehicleId;
  const TripsScreen({super.key, required this.vehicleId});

  static CollectionReference<Map<String, dynamic>> _tripsColl(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('trip_history');

  static Color _scoreColor(int s) {
    if (s >= 90) return PremiumColors.success;
    if (s >= 75) return PremiumColors.lime;
    return PremiumColors.ember;
  }

  static String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  static String _formatDate(Timestamp? ts) {
    if (ts == null) return '—';
    final d = ts.toDate();
    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[d.month - 1]} ${d.day}';
  }

  static String _formatTime(Timestamp? ts) {
    if (ts == null) return '—';
    final d = ts.toDate();
    final h = d.hour;
    final m = d.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final vehicles = context.watch<VehicleProvider>().vehicles;
    final vehicle = vehicles.where((v) => v.id == vehicleId).firstOrNull;
    final eyebrow = vehicle?.name ?? 'Vehicle';

    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(
              title: 'Trip history',
              eyebrow: eyebrow,
              onBack: () => context.pop(),
              compact: true,
              actions: [
                TrackrIconButton('share', onTap: () async {
                  if (uid == null) return;
                  final snap = await _tripsColl(uid)
                      .where('vehicleId', isEqualTo: vehicleId)
                      .get();
                  final count = snap.docs.length;
                  await Clipboard.setData(ClipboardData(
                      text: '$eyebrow — $count trips recorded in Trackr.'));
                  if (context.mounted) {
                    TrackrToast.success(context, 'Summary copied.');
                  }
                }),
              ],
            ),
            Expanded(
              child: uid == null
                  ? const _TripsEmpty(reason: 'Sign in to view trip history.')
                  : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _tripsColl(uid)
                          .where('vehicleId', isEqualTo: vehicleId)
                          .orderBy('startTime', descending: true)
                          .limit(100)
                          .snapshots(),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                                color: PremiumColors.primary),
                          );
                        }
                        final docs = snap.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return const _TripsEmpty(
                              reason:
                                  'No trips recorded yet. Trips are logged automatically when your tracker is active.');
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                              PremiumSpacing.xl, 0, PremiumSpacing.xl, 100),
                          itemCount: docs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final d = docs[i].data();
                            final id = docs[i].id;
                            final dist = (d['distanceMiles'] ??
                                    d['totalDistance'] ??
                                    0)
                                .toDouble();
                            final dur = (d['durationSeconds'] ?? 0) as int;
                            final score = (d['score'] ?? 0) as int;
                            final from = d['startAddress'] as String? ?? '—';
                            final to = d['endAddress'] as String? ?? '—';
                            final date = _formatDate(
                                d['startTime'] as Timestamp?);
                            final startT = _formatTime(
                                d['startTime'] as Timestamp?);
                            final endT = _formatTime(
                                d['endTime'] as Timestamp?);

                            return Material(
                              color: PremiumColors.card,
                              borderRadius:
                                  BorderRadius.circular(PremiumRadius.md),
                              child: InkWell(
                                borderRadius:
                                    BorderRadius.circular(PremiumRadius.md),
                                onTap: () => context.push('/trip/$id'),
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                      PremiumSpacing.md),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: PremiumColors.primary
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Center(
                                            child: TrackrIcon('route',
                                                size: 18,
                                                color: PremiumColors.primary)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(children: [
                                              Text(date,
                                                  style: PremiumTextStyles
                                                      .labelSmall
                                                      .copyWith(
                                                          color: PremiumColors
                                                              .textMuted)),
                                              const SizedBox(width: 6),
                                              Text('$startT – $endT',
                                                  style: PremiumTextStyles
                                                      .labelSmall
                                                      .copyWith(
                                                          color: PremiumColors
                                                              .textMuted)),
                                            ]),
                                            const SizedBox(height: 3),
                                            Text('$from → $to',
                                                style: PremiumTextStyles
                                                    .bodySmall
                                                    .copyWith(
                                                        color: PremiumColors
                                                            .textPrimary),
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                            const SizedBox(height: 2),
                                            Text(
                                                '${dist.toStringAsFixed(1)} mi · ${_formatDuration(dur)}',
                                                style: PremiumTextStyles
                                                    .bodySmall
                                                    .copyWith(
                                                        color: PremiumColors
                                                            .textMuted)),
                                          ],
                                        ),
                                      ),
                                      if (score > 0) ...[
                                        const SizedBox(width: 8),
                                        Column(
                                          children: [
                                            Text('$score',
                                                style: PremiumTextStyles
                                                    .titleMedium
                                                    .copyWith(
                                                        color:
                                                            _scoreColor(score),
                                                        fontSize: 20)),
                                            Text('score',
                                                style: PremiumTextStyles
                                                    .labelSmall
                                                    .copyWith(
                                                        color: PremiumColors
                                                            .textMuted)),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripsEmpty extends StatelessWidget {
  final String reason;
  const _TripsEmpty({required this.reason});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(PremiumSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: PremiumSpacing.xl),
            NoteBox(icon: 'route', tone: 'info', text: reason),
          ],
        ),
      );
}

// ── TRIP DETAIL ────────────────────────────────────────────────────────────
class TripDetailScreen extends StatefulWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});
  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  MapLibreMapController? _mapCtrl;
  bool _routeAdded = false;

  static const String _mapStyle = '''
{
  "version": 8,
  "sources": {
    "osm": {
      "type": "raster",
      "tiles": ["https://tile.openstreetmap.org/{z}/{x}/{y}.png"],
      "tileSize": 256,
      "attribution": "OpenStreetMap"
    }
  },
  "layers": [{"id": "osm", "type": "raster", "source": "osm"}]
}
''';

  static Color _scoreColor(int s) {
    if (s >= 90) return PremiumColors.success;
    if (s >= 75) return PremiumColors.lime;
    return PremiumColors.ember;
  }

  static String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  static String _formatDateTime(Timestamp? ts) {
    if (ts == null) return '—';
    final d = ts.toDate();
    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final p = d.hour >= 12 ? 'PM' : 'AM';
    return '${months[d.month - 1]} ${d.day} · $h:$m $p';
  }

  Future<void> _drawRoute(List<dynamic> points) async {
    if (_routeAdded || _mapCtrl == null || points.length < 2) return;
    _routeAdded = true;
    final coords = points.map((p) {
      final lat = (p['lat'] ?? p['latitude'] ?? 0).toDouble();
      final lng = (p['lng'] ?? p['longitude'] ?? 0).toDouble();
      return LatLng(lat, lng);
    }).toList();
    await _mapCtrl!.addLine(LineOptions(
      geometry: coords,
      lineColor: '#FF2D6E',
      lineWidth: 3.5,
      lineOpacity: 0.9,
    ));
    // Fit map to route bounds
    final lats = coords.map((c) => c.latitude);
    final lngs = coords.map((c) => c.longitude);
    await _mapCtrl!.animateCamera(CameraUpdate.newLatLngBounds(
      LatLngBounds(
        southwest: LatLng(lats.reduce((a, b) => a < b ? a : b),
            lngs.reduce((a, b) => a < b ? a : b)),
        northeast: LatLng(lats.reduce((a, b) => a > b ? a : b),
            lngs.reduce((a, b) => a > b ? a : b)),
      ),
      left: 40, top: 40, right: 40, bottom: 40,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return Scaffold(
        backgroundColor: PremiumColors.background,
        body: SafeArea(
          child: Column(children: [
            TrackrHeader(title: 'Trip detail', onBack: () => context.pop()),
            const Padding(
              padding: EdgeInsets.all(PremiumSpacing.xl),
              child: NoteBox(icon: 'lock', tone: 'warn', text: 'Sign in to view trip detail.'),
            ),
          ]),
        ),
      );
    }

    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('trip_history')
            .doc(widget.tripId)
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: PremiumColors.primary));
          }
          final d = snap.data?.data();
          if (d == null) {
            return Scaffold(
              backgroundColor: PremiumColors.background,
              body: SafeArea(
                child: Column(children: [
                  TrackrHeader(title: 'Trip detail', onBack: () => context.pop()),
                  const Padding(
                    padding: EdgeInsets.all(PremiumSpacing.xl),
                    child: NoteBox(icon: 'route', tone: 'info',
                        text: 'Trip not found or no longer available.'),
                  ),
                ]),
              ),
            );
          }

          final dist = (d['distanceMiles'] ?? d['totalDistance'] ?? 0).toDouble();
          final dur = (d['durationSeconds'] ?? 0) as int;
          final score = (d['score'] ?? 0) as int;
          final avgSpeed = (d['avgSpeed'] ?? d['averageSpeed'] ?? 0).toDouble();
          final maxSpeed = (d['maxSpeed'] ?? 0).toDouble();
          final from = d['startAddress'] as String? ?? '—';
          final to = d['endAddress'] as String? ?? '—';
          final startLabel = _formatDateTime(d['startTime'] as Timestamp?);
          final endLabel = _formatDateTime(d['endTime'] as Timestamp?);
          final events = (d['events'] as List?)?.cast<String>() ?? [];
          final routePoints = (d['routePoints'] as List?) ?? [];

          // Start lat/lng for initial camera — first route point or fallback
          final startLat = routePoints.isNotEmpty
              ? (routePoints.first['lat'] ?? routePoints.first['latitude'] ?? 6.5244).toDouble()
              : 6.5244;
          final startLng = routePoints.isNotEmpty
              ? (routePoints.first['lng'] ?? routePoints.first['longitude'] ?? 3.3792).toDouble()
              : 3.3792;

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 240,
                    child: routePoints.length >= 2
                        ? MapLibreMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(startLat, startLng),
                              zoom: 13.0,
                            ),
                            styleString: _mapStyle,
                            compassEnabled: false,
                            myLocationEnabled: false,
                            scrollGesturesEnabled: false,
                            rotateGesturesEnabled: false,
                            tiltGesturesEnabled: false,
                            zoomGesturesEnabled: false,
                            onMapCreated: (ctrl) => _mapCtrl = ctrl,
                            onStyleLoadedCallback: () => _drawRoute(routePoints),
                          )
                        : MapBackdrop(
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(width: 10, height: 10,
                                      decoration: const BoxDecoration(
                                          color: PremiumColors.primary,
                                          shape: BoxShape.circle)),
                                  Container(width: 60, height: 2,
                                      color: PremiumColors.primary
                                          .withValues(alpha: 0.5)),
                                  Container(width: 10, height: 10,
                                      decoration: BoxDecoration(
                                          color: PremiumColors.primary,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white, width: 2))),
                                ],
                              ),
                            ),
                          ),
                  ),
                  Container(
                    height: 240,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, PremiumColors.background],
                        stops: const [0.55, 1],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(PremiumSpacing.lg),
                      child: GlassIconButton('arrowL', onTap: () => context.pop()),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    PremiumSpacing.xl, 0, PremiumSpacing.xl, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(startLabel,
                        style: PremiumTextStyles.bodySmall
                            .copyWith(color: PremiumColors.textMuted)),
                    const SizedBox(height: 6),
                    Text(from, style: PremiumTextStyles.titleLarge),
                    Row(children: [
                      TrackrIcon('chevD', size: 14,
                          color: PremiumColors.textMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(to,
                            style: PremiumTextStyles.bodyMedium
                                .copyWith(color: PremiumColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                    ]),
                    if (endLabel != '—') ...[
                      const SizedBox(height: 2),
                      Text('Arrived $endLabel',
                          style: PremiumTextStyles.labelSmall
                              .copyWith(color: PremiumColors.textMuted)),
                    ],
                    const SizedBox(height: PremiumSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(PremiumSpacing.md),
                      decoration: PremiumEffects.card(radius: PremiumRadius.md),
                      child: Row(children: [
                        if (score > 0) ...[
                          Expanded(child: _stat('Score', '$score', _scoreColor(score))),
                          _div(),
                        ],
                        Expanded(child: _stat('Distance', '${dist.toStringAsFixed(1)} mi', null)),
                        _div(),
                        Expanded(child: _stat('Duration', _formatDuration(dur), null)),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(PremiumSpacing.md),
                      decoration: PremiumEffects.card(radius: PremiumRadius.md),
                      child: Row(children: [
                        Expanded(child: _stat('Top speed', maxSpeed > 0 ? '${maxSpeed.round()} mph' : '—', null)),
                        _div(),
                        Expanded(child: _stat('Avg speed', avgSpeed > 0 ? '${avgSpeed.round()} mph' : '—', null)),
                        _div(),
                        Expanded(child: _stat('Events', '${events.length}',
                            events.isEmpty ? null : PremiumColors.ember)),
                      ]),
                    ),
                    if (events.isNotEmpty) ...[
                      const SizedBox(height: PremiumSpacing.md),
                      const GroupLabel('Driving events'),
                      ListGroup(children: [
                        for (final e in events)
                          SettingRow(icon: 'alert', title: e,
                              tone: PremiumColors.ember),
                      ]),
                    ],
                    const SizedBox(height: PremiumSpacing.md),
                    SoftButton('Export trip report', icon: 'share', onTap: () {
                      TrackrToast.info(context, 'Trip export coming soon.');
                    }),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(String label, String value, Color? color) => Column(
        children: [
          Text(value,
              style: PremiumTextStyles.titleMedium
                  .copyWith(color: color, fontSize: 19)),
          const SizedBox(height: 2),
          Text(label,
              style: PremiumTextStyles.labelSmall
                  .copyWith(color: PremiumColors.textMuted)),
        ],
      );

  Widget _div() =>
      Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.08));
}

// ── KILL SWITCH ────────────────────────────────────────────────────────────
class KillSwitchScreen extends StatefulWidget {
  final String vehicleId;
  const KillSwitchScreen({super.key, required this.vehicleId});
  @override
  State<KillSwitchScreen> createState() => _KillSwitchScreenState();
}

class _KillSwitchScreenState extends State<KillSwitchScreen> {
  bool _armed = false;

  @override
  Widget build(BuildContext context) {
    final v = TrackrData.vehicleById(widget.vehicleId);
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(
              title: 'Engine kill switch',
              eyebrow: v.name,
              subtitle: 'Immobilises the ignition circuit remotely when parked. Never while driving.',
              onBack: () => context.pop(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(PremiumSpacing.xl),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(PremiumSpacing.lg),
                      decoration: BoxDecoration(
                        color: (_armed ? PremiumColors.ember : PremiumColors.card).withValues(alpha: _armed ? 0.1 : 1),
                        borderRadius: BorderRadius.circular(PremiumRadius.lg),
                        border: Border.all(color: _armed ? PremiumColors.ember.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.07)),
                      ),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => _armed = !_armed),
                            child: Container(
                              width: 100, height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _armed ? PremiumColors.ember : PremiumColors.cardElevated,
                                boxShadow: _armed ? [BoxShadow(color: PremiumColors.ember.withValues(alpha: 0.4), blurRadius: 30, spreadRadius: 4)] : null,
                              ),
                              child: Center(child: TrackrIcon('power', size: 42, color: _armed ? Colors.white : PremiumColors.textMuted)),
                            ),
                          ),
                          const SizedBox(height: PremiumSpacing.lg),
                          Text(_armed ? 'Armed — engine immobilised' : 'Disarmed — engine running normally',
                              style: PremiumTextStyles.titleMedium.copyWith(color: _armed ? PremiumColors.ember : PremiumColors.textPrimary)),
                          const SizedBox(height: 4),
                          Text(
                            _armed ? 'Tap to disarm and allow ignition' : 'Tap to arm and block ignition',
                            style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: PremiumSpacing.lg),
                    NoteBox(
                      icon: 'shield',
                      tone: _armed ? 'warn' : 'info',
                      text: _armed
                          ? 'Kill switch is active. The vehicle cannot be started. Disarm before handing over the keys.'
                          : 'Kill switch is off. Arm it only when the vehicle is safely parked.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── SPEED LIMIT ────────────────────────────────────────────────────────────
class SpeedLimitScreen extends StatefulWidget {
  final String vehicleId;
  const SpeedLimitScreen({super.key, required this.vehicleId});
  @override
  State<SpeedLimitScreen> createState() => _SpeedLimitScreenState();
}

class _SpeedLimitScreenState extends State<SpeedLimitScreen> {
  bool _enabled = true;
  double _limit = 80;

  @override
  Widget build(BuildContext context) {
    final v = TrackrData.vehicleById(widget.vehicleId);
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Speed alerts', eyebrow: v.name, onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, PremiumSpacing.xl),
                children: [
                  ListGroup(children: [
                    SettingSwitch(icon: 'speed', title: 'Speed alerts', sub: 'Notify when over limit', initial: _enabled,
                        onChanged: (v) => setState(() => _enabled = v)),
                  ]),
                  if (_enabled) ...[
                    const SizedBox(height: PremiumSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(PremiumSpacing.lg),
                      decoration: PremiumEffects.card(),
                      child: Column(
                        children: [
                          Text('${_limit.round()} mph',
                              style: PremiumTextStyles.displayMedium.copyWith(color: _limit > 100 ? PremiumColors.ember : PremiumColors.textPrimary)),
                          const SizedBox(height: 4),
                          Text('alert threshold', style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
                          const SizedBox(height: PremiumSpacing.md),
                          Slider(
                            value: _limit,
                            min: 20,
                            max: 180,
                            divisions: 32,
                            activeColor: _limit > 100 ? PremiumColors.ember : PremiumColors.primary,
                            inactiveColor: Colors.white.withValues(alpha: 0.1),
                            onChanged: (val) => setState(() => _limit = val),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('20 mph', style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.textMuted)),
                              Text('180 mph', style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.textMuted)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: PremiumSpacing.md),
                    const NoteBox(icon: 'bell', tone: 'info', text: 'You get a push notification and the speed is logged in the trip report.'),
                  ],
                  const SizedBox(height: PremiumSpacing.lg),
                  PrimaryButton('Save', icon: 'check', onTap: () => context.pop()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── SHARE LOCATION ─────────────────────────────────────────────────────────
class ShareLocationScreen extends StatefulWidget {
  final String vehicleId;
  const ShareLocationScreen({super.key, required this.vehicleId});
  @override
  State<ShareLocationScreen> createState() => _ShareLocationScreenState();
}

class _ShareLocationScreenState extends State<ShareLocationScreen> {
  bool _shared = false;
  static const _durations = ['1 hour', '4 hours', '24 hours', 'Until I stop'];

  @override
  Widget build(BuildContext context) {
    final v = TrackrData.vehicleById(widget.vehicleId);
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(
              title: 'Share location',
              eyebrow: v.name,
              subtitle: 'Creates a private link — no account needed for the recipient.',
              onBack: () => context.pop(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(PremiumSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('Expires after'),
                    const SegControl(options: _durations),
                    const SizedBox(height: PremiumSpacing.lg),
                    if (_shared)
                      Container(
                        padding: const EdgeInsets.all(PremiumSpacing.md),
                        decoration: PremiumEffects.card(radius: PremiumRadius.md),
                        child: Row(
                          children: [
                            const TrackrIcon('link', size: 18, color: PremiumColors.primary),
                            const SizedBox(width: 10),
                            Expanded(child: Text('trackr.app/share/aBc12xYz', style: PremiumTextStyles.mono(12.5, color: PremiumColors.textPrimary))),
                            SoftButton('Copy', block: false, large: false, onTap: () {
                        TrackrToast.success(context, 'Link copied.');
                      }),
                          ],
                        ),
                      )
                    else
                      PrimaryButton('Generate link', icon: 'share', onTap: () => setState(() => _shared = true)),
                    if (_shared) ...[
                      const SizedBox(height: 10),
                      SoftButton('Share via…', icon: 'share', onTap: () {
                        TrackrToast.info(context, 'System share coming soon.');
                      }),
                      const SizedBox(height: PremiumSpacing.md),
                      const NoteBox(icon: 'shield', tone: 'info', text: 'The link is read-only and expires automatically. You can revoke it anytime.'),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── HEALTH ─────────────────────────────────────────────────────────────────
class HealthScreen extends StatelessWidget {
  final String vehicleId;
  const HealthScreen({super.key, required this.vehicleId});

  @override
  Widget build(BuildContext context) {
    final v = TrackrData.vehicleById(vehicleId);
    final device = TrackrData.devices[vehicleId];
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Device health', eyebrow: v.name, onBack: () => context.pop()),
            if (device == null)
              const Expanded(child: Center(child: Text('No device paired')))
            else
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, PremiumSpacing.xl),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(PremiumSpacing.md),
                      decoration: PremiumEffects.card(),
                      child: Row(
                        children: [
                          Container(
                            width: 48, height: 48,
                            decoration: BoxDecoration(color: PremiumColors.primary.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(PremiumRadius.md)),
                            child: const Center(child: TrackrIcon('chip', size: 24, color: PremiumColors.primary)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(device.model, style: PremiumTextStyles.titleSmall),
                                Text(device.serial, style: PremiumTextStyles.mono(11, color: PremiumColors.textMuted)),
                              ],
                            ),
                          ),
                          StatusPill(color: PremiumColors.success, label: 'Online'),
                        ],
                      ),
                    ),
                    const SizedBox(height: PremiumSpacing.md),
                    StatTriple([
                      ('${device.battery}%', 'Device battery', device.battery < 30 ? PremiumColors.ember : null),
                      ('${device.signal}/5', 'Signal strength', null),
                      (device.firmware, 'Firmware', null),
                    ]),
                    const SizedBox(height: PremiumSpacing.md),
                    ListGroup(children: [
                      SettingRow(icon: 'sim', title: 'SIM', sub: device.sim),
                      SettingRow(icon: 'clock', title: 'Installed', sub: device.installed),
                      SettingRow(icon: 'refresh', title: 'Check for update', onTap: () {
                        TrackrToast.success(context, 'Firmware is up to date.');
                      }),
                    ]),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
