import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';

/// Audio service for playing Halo Alert notification sounds
///
/// Plays a distinctive siren sound when a stolen vehicle is detected nearby.
/// Volume is set to maximum for critical alerts.
class AudioService {
  static final AudioPlayer _player = AudioPlayer();
  static bool _isPlaying = false;

  /// Play the Halo Alert siren sound
  ///
  /// This plays a 2-3 second urgent siren pulse at maximum volume.
  /// If a sound file is not found, it fails gracefully with a debug message.
  static Future<void> playHaloAlert() async {
    try {
      if (_isPlaying) {
        debugPrint('[AudioService] Already playing, skipping duplicate alert');
        return;
      }

      _isPlaying = true;

      // Load the Halo Alert siren sound
      // TODO: Replace placeholder with actual siren MP3 file
      await _player.setAsset('assets/sounds/halo_alert.mp3');

      // Set volume to maximum for critical alert
      await _player.setVolume(1.0);

      // Play the sound
      await _player.play();

      debugPrint('[AudioService] Halo Alert siren played');
    } catch (e) {
      debugPrint('[AudioService] Failed to play Halo Alert sound: $e');
      debugPrint('[AudioService] Make sure halo_alert.mp3 exists in assets/sounds/');
    } finally {
      _isPlaying = false;
    }
  }

  /// Stop the currently playing alert sound
  static Future<void> stop() async {
    try {
      await _player.stop();
      _isPlaying = false;
      debugPrint('[AudioService] Alert sound stopped');
    } catch (e) {
      debugPrint('[AudioService] Failed to stop sound: $e');
    }
  }

  /// Dispose of the audio player (call when app is closing)
  static Future<void> dispose() async {
    try {
      await _player.dispose();
      debugPrint('[AudioService] Audio player disposed');
    } catch (e) {
      debugPrint('[AudioService] Failed to dispose player: $e');
    }
  }
}
