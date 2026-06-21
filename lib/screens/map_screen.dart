// Map tab — real MapLibre map, fleet filters, and a snapping vehicle sheet.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';

import '../data/trackr_data.dart';
import '../providers/vehicle_provider.dart';
import '../utils/premium_design_system.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_icon.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  MapLibreMapController? _controller;
  final _sheetCtrl = DraggableScrollableController();
  String _filter = 'All';
  TrackrVehicle? _selected;

  static const _lagos = LatLng(6.5244, 3.3792);

  @override
  void dispose() {
    _sheetCtrl.dispose();
    super.dispose();
  }

  // Tap the handle pill to cycle: peek → open → collapsed → peek
  void _cycleSheet() {
    final size = _sheetCtrl.isAttached ? _sheetCtrl.size : 0.28;
    final target = size < 0.35 ? 0.72 : (size < 0.8 ? 0.14 : 0.28);
    _sheetCtrl.animateTo(
      target,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
    );
  }

  List<TrackrVehicle> _filtered(List<TrackrVehicle> vehicles) {
    return vehicles.where((v) {
      final matches = switch (_filter) {
        'Active' => v.isActive,
        'Parked' => v.status == 'parked',
        'Stolen' => v.isStolen || v.status == 'alert',
        'Tracked' => v.hasTracker,
        _ => true,
      };
      return matches;
    }).toList(growable: false);
  }

  List<TrackrVehicle> _located(List<TrackrVehicle> vehicles) =>
      vehicles.where((v) => v.hasLocation).toList(growable: false);

  Future<void> _focus(TrackrVehicle vehicle) async {
    setState(() => _selected = vehicle);
    if (vehicle.hasLocation) {
      await _controller?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(vehicle.latitude, vehicle.longitude),
          15.5,
        ),
        duration: const Duration(milliseconds: 520),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VehicleProvider>();
    final vehicles = provider.vehicles;
    final filtered = _filtered(vehicles);
    final located = _located(filtered);
    final active = vehicles.where((v) => v.isActive).length;

    return Stack(
      children: [
        Positioned.fill(
          child: MapLibreMap(
            initialCameraPosition: const CameraPosition(
              target: _lagos,
              zoom: 11.5,
            ),
            styleString: _style,
            compassEnabled: false,
            myLocationEnabled: true,
            myLocationTrackingMode: MyLocationTrackingMode.none,
            onMapCreated: (controller) => _controller = controller,
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _MarkerOverlay(
                vehicles: located,
                selectedId: _selected?.id,
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: PremiumSpacing.lg, vertical: PremiumSpacing.sm),
            child: Row(
              children: [
                _StatusBadge(
                  label: vehicles.isEmpty
                      ? 'No vehicles'
                      : '$active of ${vehicles.length} online',
                ),
                const Spacer(),
                GlassIconButton('sliders', onTap: _showFilters),
              ],
            ),
          ),
        ),
        DraggableScrollableSheet(
          controller: _sheetCtrl,
          initialChildSize: 0.28,
          minChildSize: 0.14,
          maxChildSize: 0.72,
          snap: true,
          snapSizes: const [0.14, 0.28, 0.72],
          builder: (context, scrollController) {
            return _VehicleSheet(
              controller: scrollController,
              loading: provider.loading,
              vehicles: filtered,
              selected: _selected,
              filter: _filter,
              onOpenNetwork: () => context.push('/alerts'),
              onVehicleTap: _focus,
              onHandleTap: _cycleSheet,
            );
          },
        ),
      ],
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      backgroundColor: PremiumColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(PremiumRadius.xl)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(PremiumRadius.pill),
                ),
              ),
              const SizedBox(height: 18),
              for (final item in [
                'All',
                'Tracked',
                'Active',
                'Parked',
                'Stolen'
              ])
                ListTile(
                  onTap: () {
                    setState(() => _filter = item);
                    Navigator.of(ctx).pop();
                  },
                  leading: TrackrIcon(
                    item == 'Stolen'
                        ? 'alert'
                        : item == 'Tracked'
                            ? 'chip'
                            : 'car',
                    size: 18,
                    color: item == _filter
                        ? PremiumColors.primary
                        : PremiumColors.textMuted,
                  ),
                  title: Text(item,
                      style: PremiumTextStyles.bodyMedium.copyWith(
                        color: item == _filter
                            ? PremiumColors.primary
                            : PremiumColors.textPrimary,
                        fontWeight:
                            item == _filter ? FontWeight.w700 : FontWeight.w500,
                      )),
                  trailing: item == _filter
                      ? const TrackrIcon('check',
                          size: 16, color: PremiumColors.primary)
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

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
  "layers": [
    {"id": "osm", "type": "raster", "source": "osm"}
  ]
}
''';
}

class _MarkerOverlay extends CustomPainter {
  final List<TrackrVehicle> vehicles;
  final String? selectedId;
  _MarkerOverlay({required this.vehicles, required this.selectedId});

  @override
  void paint(Canvas canvas, Size size) {
    if (vehicles.isEmpty) return;
    final lats = vehicles.map((v) => v.latitude).toList();
    final lngs = vehicles.map((v) => v.longitude).toList();
    final minLat = lats.reduce((a, b) => a < b ? a : b);
    final maxLat = lats.reduce((a, b) => a > b ? a : b);
    final minLng = lngs.reduce((a, b) => a < b ? a : b);
    final maxLng = lngs.reduce((a, b) => a > b ? a : b);
    final latSpan = (maxLat - minLat).abs() < 0.001 ? 0.01 : maxLat - minLat;
    final lngSpan = (maxLng - minLng).abs() < 0.001 ? 0.01 : maxLng - minLng;

    for (final v in vehicles) {
      final x = 40 + ((v.longitude - minLng) / lngSpan) * (size.width - 80);
      final y = 120 + ((maxLat - v.latitude) / latSpan) * (size.height * 0.48);
      final center =
          Offset(x.clamp(28, size.width - 28), y.clamp(90, size.height - 220));
      final selected = v.id == selectedId;
      final color = v.statusColor;
      canvas.drawCircle(
        center,
        selected ? 24 : 19,
        Paint()..color = color.withValues(alpha: selected ? 0.28 : 0.16),
      );
      canvas.drawCircle(center, selected ? 11 : 9, Paint()..color = color);
      canvas.drawCircle(
        center,
        selected ? 11 : 9,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MarkerOverlay oldDelegate) =>
      oldDelegate.vehicles != vehicles || oldDelegate.selectedId != selectedId;
}

class _StatusBadge extends StatelessWidget {
  final String label;
  const _StatusBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(PremiumRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: PremiumColors.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Text(label, style: PremiumTextStyles.labelMedium),
        ],
      ),
    );
  }
}

class _VehicleSheet extends StatelessWidget {
  final ScrollController controller;
  final bool loading;
  final List<TrackrVehicle> vehicles;
  final TrackrVehicle? selected;
  final String filter;
  final VoidCallback onOpenNetwork;
  final ValueChanged<TrackrVehicle> onVehicleTap;
  final VoidCallback onHandleTap;

  const _VehicleSheet({
    required this.controller,
    required this.loading,
    required this.vehicles,
    required this.selected,
    required this.filter,
    required this.onOpenNetwork,
    required this.onVehicleTap,
    required this.onHandleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: PremiumColors.card,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(PremiumRadius.xl)),
        border: Border.all(color: PremiumColors.lineSoft),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, -8),
          )
        ],
      ),
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
            PremiumSpacing.lg, 10, PremiumSpacing.lg, 120),
        children: [
          // Tappable handle — cycles peek → open → collapsed on web where
          // click-drag is less natural than touch-drag.
          GestureDetector(
            onTap: onHandleTap,
            behavior: HitTestBehavior.translucent,
            child: Center(
              child: Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(bottom: PremiumSpacing.md),
                decoration: BoxDecoration(
                  color: PremiumColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Text(filter == 'All' ? 'Vehicles' : filter,
                  style: PremiumTextStyles.titleMedium),
              const Spacer(),
              GestureDetector(
                onTap: onOpenNetwork,
                child: Row(
                  children: [
                    Text('Network',
                        style: PremiumTextStyles.labelMedium
                            .copyWith(color: PremiumColors.textSecondary)),
                    const SizedBox(width: 2),
                    TrackrIcon('chevR',
                        size: 14, color: PremiumColors.textSecondary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: PremiumSpacing.md),
          if (loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: PremiumColors.primary),
              ),
            )
          else if (vehicles.isEmpty)
            Padding(
              padding: const EdgeInsets.all(18),
              child: Text('No vehicles match this filter',
                  textAlign: TextAlign.center,
                  style: PremiumTextStyles.bodySmall
                      .copyWith(color: PremiumColors.textMuted)),
            )
          else
            for (final v in vehicles) ...[
              _VehicleRow(
                vehicle: v,
                selected: selected?.id == v.id,
                onTap: () => onVehicleTap(v),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _VehicleRow extends StatelessWidget {
  final TrackrVehicle vehicle;
  final bool selected;
  final VoidCallback onTap;
  const _VehicleRow({
    required this.vehicle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? PremiumColors.primary.withValues(alpha: 0.08)
          : PremiumColors.cardElevated,
      borderRadius: BorderRadius.circular(PremiumRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: vehicle.statusColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: TrackrIcon(vehicle.isStolen ? 'alert' : 'car',
                      size: 18, color: vehicle.statusColor),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vehicle.name, style: PremiumTextStyles.labelMedium),
                    const SizedBox(height: 2),
                    Text(
                      vehicle.hasLocation
                          ? '${vehicle.currentAddress.isEmpty ? 'Live position' : vehicle.currentAddress} · ${vehicle.currentSpeed} mph'
                          : 'No GPS location yet',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PremiumTextStyles.bodySmall
                          .copyWith(color: PremiumColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (vehicle.isStolen)
                DangerButton('Spotted',
                    block: false,
                    large: false,
                    onTap: () => context.push('/sighting'))
              else
                SoftButton('Open',
                    block: false,
                    large: false,
                    onTap: () => context.push('/vehicle/${vehicle.id}')),
            ],
          ),
        ),
      ),
    );
  }
}
