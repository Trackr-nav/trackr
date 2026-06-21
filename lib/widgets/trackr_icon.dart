// Custom stroke-icon system — 24px grid, 1.7px stroke, round caps & joins.
// Renders SVGs from assets/icons/ and tints by the supplied colour.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/premium_design_system.dart';

class TrackrIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  const TrackrIcon(this.name, {super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? Colors.white;
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
    );
  }
}

class TrackrIconGradient extends StatelessWidget {
  final String name;
  final double size;
  const TrackrIconGradient(this.name, {super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [PremiumColors.lime, PremiumColors.primary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: SvgPicture.asset(
        'assets/icons/$name.svg',
        width: size,
        height: size,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      ),
    );
  }
}

/// Every icon name shipped in assets/icons/.
class TrackrIcons {
  static const String fleet = 'fleet',
      map = 'map',
      radar = 'radar',
      stats = 'stats',
      user = 'user',
      search = 'search',
      plus = 'plus',
      bell = 'bell',
      shield = 'shield',
      alert = 'alert',
      pin = 'pin',
      chevR = 'chevR',
      chevL = 'chevL',
      chevD = 'chevD',
      x = 'x',
      check = 'check',
      lock = 'lock',
      crown = 'crown',
      eye = 'eye',
      share = 'share',
      settings = 'settings',
      broadcast = 'broadcast',
      phone = 'phone',
      camera = 'camera',
      battery = 'battery',
      gauge = 'gauge',
      route = 'route',
      upright = 'upright',
      filter = 'filter',
      dots = 'dots',
      qr = 'qr',
      sun = 'sun',
      moon = 'moon',
      mail = 'mail',
      key = 'key',
      car = 'car',
      clock = 'clock',
      arrowL = 'arrowL',
      sliders = 'sliders',
      flag = 'flag',
      zap = 'zap',
      nav = 'nav',
      headset = 'headset',
      power = 'power',
      fence = 'fence',
      target = 'target',
      minus = 'minus',
      layers = 'layers',
      card = 'card',
      chip = 'chip',
      finger = 'finger',
      globe = 'globe',
      ruler = 'ruler',
      doc = 'doc',
      trash = 'trash',
      download = 'download',
      logout = 'logout',
      signal = 'signal',
      info = 'info',
      edit = 'edit',
      cal = 'cal',
      star = 'star',
      play = 'play',
      history = 'history',
      building = 'building',
      fuel = 'fuel',
      home = 'home',
      school = 'school',
      bag = 'bag',
      speed = 'speed',
      link = 'link',
      add = 'add';
}
