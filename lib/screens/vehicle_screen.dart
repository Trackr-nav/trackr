// /vehicle/:id — detail + the premium tracker panel.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';
import '../utils/premium_design_system.dart';
import '../data/trackr_data.dart';
import '../providers/vehicle_provider.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_lists.dart';

class VehicleScreen extends StatelessWidget {
  final String id;
  const VehicleScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final v = _vehicleFor(context);
    if (v == null) {
      return Scaffold(
        backgroundColor: PremiumColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(PremiumSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrackrHeader(
                    title: 'Vehicle detail', onBack: () => context.pop()),
                const SizedBox(height: PremiumSpacing.lg),
                const NoteBox(
                  icon: 'alert',
                  tone: 'warn',
                  text:
                      'This vehicle is not available in your live fleet data.',
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 130),
        children: [
          _hero(context, v),
          Padding(
            padding: const EdgeInsets.all(PremiumSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (v.isStolen) ...[
                  _stolenBanner(context, v),
                  const SizedBox(height: PremiumSpacing.md)
                ],
                _stats(v),
                const SizedBox(height: PremiumSpacing.md),
                _infoCard(v),
                const SizedBox(height: PremiumSpacing.md),
                if (v.hasTracker)
                  _trackerPanel(context, v)
                else
                  _lockedPanel(context),
                const SizedBox(height: PremiumSpacing.md),
                Row(
                  children: [
                    Expanded(
                        child: GhostButton('Live map',
                            icon: 'map', onTap: () => context.go('/app'))),
                    const SizedBox(width: 10),
                    Expanded(
                        child: GhostButton('Trips',
                            icon: 'route',
                            onTap: () => context.push('/trips/${v.id}'))),
                  ],
                ),
                const SizedBox(height: PremiumSpacing.md),
                if (v.isStolen)
                  SoftButton('Mark as recovered',
                      icon: 'check', onTap: () => context.push('/recovered'))
                else
                  _ReportStolenButton(onTap: () => context.push('/report')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context, TrackrVehicle v) {
    return SizedBox(
      height: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (v.hasLocation)
            _VehicleMapHero(v: v)
          else
            MapBackdrop(
              child: Center(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: v.statusColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: v.statusColor.withValues(alpha: 0.5),
                          blurRadius: 22,
                          spreadRadius: 2)
                    ],
                  ),
                  child: const Center(
                      child: TrackrIcon('pin', size: 20, color: Colors.white)),
                ),
              ),
            ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  PremiumColors.background.withValues(alpha: 0.5),
                  PremiumColors.background
                ],
                stops: const [0.4, 0.78, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: PremiumSpacing.lg, vertical: PremiumSpacing.sm),
              child: Row(
                children: [
                  GlassIconButton('arrowL', onTap: () => context.pop()),
                  const Spacer(),
                  GlassIconButton('dots',
                      onTap: () => _showVehicleOptions(context, v)),
                ],
              ),
            ),
          ),
          Positioned(
            left: PremiumSpacing.xl,
            right: PremiumSpacing.xl,
            bottom: PremiumSpacing.lg,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.name,
                          style: PremiumTextStyles.displaySmall
                              .copyWith(fontSize: 24)),
                      const SizedBox(height: 4),
                      Text(
                          '${v.make} ${v.model} · ${v.year} · ${v.licensePlate}',
                          style: PremiumTextStyles.mono(12,
                              color: PremiumColors.textMuted)),
                    ],
                  ),
                ),
                StatusPill(color: v.statusColor, label: v.statusLabel),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TrackrVehicle? _vehicleFor(BuildContext context) {
    final vehicles = context.watch<VehicleProvider>().vehicles;
    for (final vehicle in vehicles) {
      if (vehicle.id == id) return vehicle;
    }
    return null;
  }

  void _showVehicleOptions(BuildContext context, TrackrVehicle v) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: PremiumColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(PremiumRadius.lg)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(PremiumSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Vehicle options', style: PremiumTextStyles.titleMedium),
              const SizedBox(height: PremiumSpacing.md),
              ListGroup(children: [
                SettingRow(
                    icon: 'map',
                    title: 'Open on live map',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.go('/app');
                    }),
                SettingRow(
                    icon: 'share',
                    title: 'Share location',
                    sub: v.hasTracker
                        ? 'Create a temporary link'
                        : 'Pair a tracker first',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push('/share/${v.id}');
                    }),
                SettingRow(
                    icon: 'chip',
                    title: 'Tracker settings',
                    sub: v.hasTracker
                        ? 'Device health and controls'
                        : 'Pair a tracker',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push(v.hasTracker
                          ? '/health/${v.id}'
                          : '/settings/devices');
                    }),
                SettingRow(
                    icon: v.isStolen ? 'check' : 'alert',
                    title: v.isStolen ? 'Mark as recovered' : 'Report stolen',
                    tone: v.isStolen
                        ? PremiumColors.success
                        : PremiumColors.ember,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push(v.isStolen ? '/recovered' : '/report');
                    }),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stolenBanner(BuildContext context, TrackrVehicle v) {
    return Container(
      padding: const EdgeInsets.all(PremiumSpacing.md),
      decoration: BoxDecoration(
        color: PremiumColors.ember.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        border: Border.all(color: PremiumColors.ember.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          TrackrIcon('broadcast', size: 22, color: PremiumColors.ember),
          const SizedBox(width: PremiumSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Broadcasting to 1,840 guardians',
                    style: PremiumTextStyles.titleSmall),
                const SizedBox(height: 2),
                Text('Last ping ${v.updatedLabel} · ${v.currentAddress}',
                    style: PremiumTextStyles.bodySmall
                        .copyWith(color: PremiumColors.textSecondary)),
              ],
            ),
          ),
          SoftButton('View',
              block: false, large: false, onTap: () => context.push('/alerts')),
        ],
      ),
    );
  }

  Widget _stats(TrackrVehicle v) {
    Widget tile(String k, String unit, String l) => Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: PremiumSpacing.md),
            decoration: PremiumEffects.card(radius: PremiumRadius.md),
            child: Column(
              children: [
                Text.rich(TextSpan(
                  style: PremiumTextStyles.displaySmall.copyWith(fontSize: 26),
                  children: [
                    TextSpan(text: k),
                    TextSpan(
                        text: unit,
                        style: PremiumTextStyles.bodySmall
                            .copyWith(color: PremiumColors.textMuted)),
                  ],
                )),
                const SizedBox(height: 3),
                Text(l,
                    style: PremiumTextStyles.labelSmall
                        .copyWith(color: PremiumColors.textMuted)),
              ],
            ),
          ),
        );
    return Row(
      children: [
        tile(v.isActive ? '${v.currentSpeed}' : '0', ' mph', 'Speed'),
        tile('${v.chargeLevel}', '%', v.chargeLabel),
        tile('${v.distanceTotal}', ' mi', 'Trip total'),
      ],
    );
  }

  Widget _infoCard(TrackrVehicle v) {
    final rows = [
      ('pin', 'Location', v.currentAddress),
      ('gauge', 'Status', v.statusLabel),
      ('route', 'VIN', v.vin),
      ('clock', 'Updated', v.updatedLabel),
    ];
    return Container(
      decoration: PremiumEffects.card(),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: PremiumSpacing.md, vertical: 13),
              decoration: BoxDecoration(
                border: i == rows.length - 1
                    ? null
                    : Border(
                        bottom: BorderSide(
                            color: Colors.white.withValues(alpha: 0.06))),
              ),
              child: Row(
                children: [
                  TrackrIcon(rows[i].$1,
                      size: 18, color: PremiumColors.textMuted),
                  const SizedBox(width: 10),
                  Text(rows[i].$2,
                      style: PremiumTextStyles.bodyMedium
                          .copyWith(color: PremiumColors.textSecondary)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(rows[i].$3,
                        textAlign: TextAlign.start,
                        overflow: TextOverflow.ellipsis,
                        style: PremiumTextStyles.mono(12.5,
                            color: PremiumColors.textPrimary)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _trackerPanel(BuildContext context, TrackrVehicle v) {
    final tiles = [
      ('target', 'Locate now', 'Live position', '/locate'),
      ('fence', 'Geofences', '${v.geofenceCount} zones', '/geofence'),
      (
        'speed',
        'Speed alerts',
        v.speedLimit != null ? '${v.speedLimit} mph' : 'Off',
        '/speed'
      ),
      ('route', 'Trip history', 'Replay routes', '/trips'),
      ('share', 'Share', 'Temp. link', '/share'),
      ('fuel', 'Health', 'Battery & device', '/health'),
    ];
    return Container(
      padding: const EdgeInsets.all(PremiumSpacing.md),
      decoration: PremiumEffects.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                    color: PremiumColors.primary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10)),
                child: const Center(
                    child: TrackrIcon('chip',
                        size: 20, color: PremiumColors.primary)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tracker controls',
                        style: PremiumTextStyles.titleSmall),
                    Text('Trackr One · live',
                        style: PremiumTextStyles.bodySmall
                            .copyWith(color: PremiumColors.textMuted)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: PremiumColors.markGradient,
                  borderRadius: BorderRadius.circular(PremiumRadius.pill),
                ),
                child: Text('PREMIUM',
                    style: PremiumTextStyles.labelSmall.copyWith(
                        color: PremiumColors.limeInk,
                        fontSize: 9.5,
                        letterSpacing: 1)),
              ),
            ],
          ),
          const SizedBox(height: PremiumSpacing.md),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.92,
            children: [
              for (final t in tiles)
                _TrackerTile(
                    icon: t.$1,
                    label: t.$2,
                    sub: t.$3,
                    onTap: () => context.push('${t.$4}/${v.id}')),
            ],
          ),
          const SizedBox(height: 8),
          Material(
            color: PremiumColors.ember.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(PremiumRadius.md),
            child: InkWell(
              borderRadius: BorderRadius.circular(PremiumRadius.md),
              onTap: () => context.push('/killswitch/${v.id}'),
              child: Container(
                padding: const EdgeInsets.all(PremiumSpacing.md),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(PremiumRadius.md),
                  border: Border.all(
                      color: PremiumColors.ember.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    TrackrIcon('power', size: 20, color: PremiumColors.ember),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Engine kill switch',
                              style: PremiumTextStyles.titleSmall
                                  .copyWith(color: PremiumColors.ember)),
                          Text('Immobilize when parked',
                              style: PremiumTextStyles.bodySmall
                                  .copyWith(color: PremiumColors.textMuted)),
                        ],
                      ),
                    ),
                    TrackrIcon('chevR', size: 18, color: PremiumColors.ember),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lockedPanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PremiumSpacing.lg),
      decoration: PremiumEffects.card(),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(PremiumRadius.md)),
            child: Center(
                child: TrackrIcon('chip',
                    size: 26, color: PremiumColors.textMuted)),
          ),
          const SizedBox(height: PremiumSpacing.md),
          Text('No tracker on this vehicle',
              style: PremiumTextStyles.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Pair a Trackr device to unlock live location, geofencing, the engine kill switch and trip history.',
            textAlign: TextAlign.center,
            style: PremiumTextStyles.bodySmall
                .copyWith(color: PremiumColors.textSecondary),
          ),
          const SizedBox(height: PremiumSpacing.md),
          PrimaryButton('Pair a tracker',
              icon: 'qr', onTap: () => context.push('/settings/devices')),
        ],
      ),
    );
  }
}

// ── Real map hero for vehicle detail ──────────────────────────────────────

class _VehicleMapHero extends StatefulWidget {
  final TrackrVehicle v;
  const _VehicleMapHero({required this.v});
  @override
  State<_VehicleMapHero> createState() => _VehicleMapHeroState();
}

class _VehicleMapHeroState extends State<_VehicleMapHero> {
  static const String _style = '''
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

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    return Stack(
      fit: StackFit.expand,
      children: [
        MapLibreMap(
          initialCameraPosition: CameraPosition(
            target: LatLng(v.latitude, v.longitude),
            zoom: 15.0,
          ),
          styleString: _style,
          compassEnabled: false,
          myLocationEnabled: false,
          scrollGesturesEnabled: false,
          rotateGesturesEnabled: false,
          tiltGesturesEnabled: false,
          zoomGesturesEnabled: false,
          onMapCreated: (_) {},
        ),
        // Vehicle position marker overlay
        IgnorePointer(
          child: CustomPaint(
            painter: _VehicleMarkerPainter(color: v.statusColor),
          ),
        ),
      ],
    );
  }
}

class _VehicleMarkerPainter extends CustomPainter {
  final Color color;
  const _VehicleMarkerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(c, 24, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawCircle(c, 11, Paint()..color = color);
    canvas.drawCircle(
      c, 11,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _VehicleMarkerPainter old) => old.color != color;
}

class _ReportStolenButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ReportStolenButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(PremiumRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(PremiumRadius.pill),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(PremiumRadius.pill),
            border: Border.all(
                color: PremiumColors.ember.withValues(alpha: 0.7), width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TrackrIcon('alert', size: 18, color: PremiumColors.ember),
              const SizedBox(width: 8),
              Text('Report stolen',
                  style: PremiumTextStyles.labelMedium
                      .copyWith(color: PremiumColors.ember)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackerTile extends StatelessWidget {
  final String icon, label, sub;
  final VoidCallback onTap;
  const _TrackerTile(
      {required this.icon,
      required this.label,
      required this.sub,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PremiumColors.cardElevated,
      borderRadius: BorderRadius.circular(PremiumRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TrackrIcon(icon, size: 20, color: PremiumColors.primary),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: PremiumTextStyles.labelSmall
                          .copyWith(fontSize: 11.5)),
                  const SizedBox(height: 1),
                  Text(sub,
                      style: PremiumTextStyles.bodySmall.copyWith(
                          color: PremiumColors.textMuted, fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
