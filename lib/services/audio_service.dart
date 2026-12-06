import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Audio service for Adhan, Azkar, and Tasbih sounds
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _loopPlayer = AudioPlayer(); // For looping adhan

  static const String _adhanVolumeKey = 'audio_adhan_volume';
  static const String _azkarVolumeKey = 'audio_azkar_volume';
  static const String _tasbihVolumeKey = 'audio_tasbih_volume';
  static const String _masterVolumeKey = 'audio_master_volume';
  static const String _adhanEnabledKey = 'audio_adhan_enabled';
  static const String _azkarEnabledKey = 'audio_azkar_enabled';
  static const String _tasbihEnabledKey = 'audio_tasbih_enabled';
  static const String _selectedAdhanKey = 'audio_selected_adhan';
  static const String _playInBackgroundKey = 'audio_play_in_background';

  // Volume settings (0.0 to 1.0)
  double _masterVolume = 1.0;
  double _adhanVolume = 1.0;
  double _azkarVolume = 0.8;
  double _tasbihVolume = 0.5;

  // Enabled states
  bool _adhanEnabled = true;
  bool _azkarEnabled = true;
  bool _tasbihEnabled = true;
  bool _playInBackground = false;

  // Selected adhan
  String _selectedAdhan = 'assets/sounds/adhan/adhan_makkah.mp3';

  // Preloaded sounds cache
  final Map<String, ByteData> _soundCache = {};

  // Getters
  double get masterVolume => _masterVolume;
  double get adhanVolume => _adhanVolume;
  double get azkarVolume => _azkarVolume;
  double get tasbihVolume => _tasbihVolume;
  bool get adhanEnabled => _adhanEnabled;
  bool get azkarEnabled => _azkarEnabled;
  bool get tasbihEnabled => _tasbihEnabled;
  bool get playInBackground => _playInBackground;
  String get selectedAdhan => _selectedAdhan;

  /// Initialize audio service
  Future<void> initialize() async {
    await loadSettings();
    await _preloadSounds();
    _setupAudioPlayer();
  }

  /// Setup audio player configuration
  void _setupAudioPlayer() {
    _audioPlayer.setReleaseMode(ReleaseMode.release);
    _loopPlayer.setReleaseMode(ReleaseMode.loop);
  }

  /// Load settings from SharedPreferences
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _masterVolume = prefs.getDouble(_masterVolumeKey) ?? 1.0;
    _adhanVolume = prefs.getDouble(_adhanVolumeKey) ?? 1.0;
    _azkarVolume = prefs.getDouble(_azkarVolumeKey) ?? 0.8;
    _tasbihVolume = prefs.getDouble(_tasbihVolumeKey) ?? 0.5;
    _adhanEnabled = prefs.getBool(_adhanEnabledKey) ?? true;
    _azkarEnabled = prefs.getBool(_azkarEnabledKey) ?? true;
    _tasbihEnabled = prefs.getBool(_tasbihEnabledKey) ?? true;
    _playInBackground = prefs.getBool(_playInBackgroundKey) ?? false;
    _selectedAdhan = prefs.getString(_selectedAdhanKey) ?? 'assets/sounds/adhan/adhan_makkah.mp3';

    await _applyVolumes();
  }

  /// Save settings
  Future<void> saveSettings({
    double? masterVolume,
    double? adhanVolume,
    double? azkarVolume,
    double? tasbihVolume,
    bool? adhanEnabled,
    bool? azkarEnabled,
    bool? tasbihEnabled,
    bool? playInBackground,
    String? selectedAdhan,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (masterVolume != null) {
      _masterVolume = masterVolume.clamp(0.0, 1.0);
      await prefs.setDouble(_masterVolumeKey, _masterVolume);
    }
    if (adhanVolume != null) {
      _adhanVolume = adhanVolume.clamp(0.0, 1.0);
      await prefs.setDouble(_adhanVolumeKey, _adhanVolume);
    }
    if (azkarVolume != null) {
      _azkarVolume = azkarVolume.clamp(0.0, 1.0);
      await prefs.setDouble(_azkarVolumeKey, _azkarVolume);
    }
    if (tasbihVolume != null) {
      _tasbihVolume = tasbihVolume.clamp(0.0, 1.0);
      await prefs.setDouble(_tasbihVolumeKey, _tasbihVolume);
    }
    if (adhanEnabled != null) {
      _adhanEnabled = adhanEnabled;
      await prefs.setBool(_adhanEnabledKey, _adhanEnabled);
    }
    if (azkarEnabled != null) {
      _azkarEnabled = azkarEnabled;
      await prefs.setBool(_azkarEnabledKey, _azkarEnabled);
    }
    if (tasbihEnabled != null) {
      _tasbihEnabled = tasbihEnabled;
      await prefs.setBool(_tasbihEnabledKey, _tasbihEnabled);
    }
    if (playInBackground != null) {
      _playInBackground = playInBackground;
      await prefs.setBool(_playInBackgroundKey, _playInBackground);
    }
    if (selectedAdhan != null) {
      _selectedAdhan = selectedAdhan;
      await prefs.setString(_selectedAdhanKey, _selectedAdhan);
    }

    await _applyVolumes();
  }

  /// Apply volumes to players
  Future<void> _applyVolumes() async {
    await _audioPlayer.setVolume(_masterVolume);
    await _loopPlayer.setVolume(_masterVolume);
  }

  /// Preload commonly used sounds
  Future<void> _preloadSounds() async {
    const soundsToPreload = [
      'assets/sounds/tasbih/click.mp3',
      'assets/sounds/tasbih/complete.mp3',
      'assets/sounds/azkar/ayatul_kursi.mp3',
      'assets/sounds/azkar/subhanallah_wabihamdihi.mp3',
    ];

    for (final sound in soundsToPreload) {
      try {
        final data = await rootBundle.load(sound);
        _soundCache[sound] = data;
      } catch (e) {
        // Sound not found, will load on demand
      }
    }
  }

  /// Play a sound from assets
  Future<void> playSound(String assetPath, {double? volume, bool loop = false}) async {
    try {
      final player = loop ? _loopPlayer : _audioPlayer;
      final effectiveVolume = (volume ?? 1.0) * _masterVolume;

      // Try to play from cache first
      if (_soundCache.containsKey(assetPath)) {
        await player.play(BytesSource(_soundCache[assetPath]!.buffer.asUint8List()));
      } else {
        await player.play(AssetSource(assetPath));
      }

      await player.setVolume(effectiveVolume);
    } catch (e) {
      // Silently fail - sound not critical
      print('AudioService: Failed to play $assetPath - $e');
    }
  }

  /// Play Adhan
  Future<void> playAdhan({bool loop = false}) async {
    if (!_adhanEnabled) return;
    await playSound(_selectedAdhan, volume: _adhanVolume, loop: loop);
  }

  /// Stop Adhan (if looping)
  Future<void> stopAdhan() async {
    await _loopPlayer.stop();
  }

  /// Play Azkar audio
  Future<void> playAzkar(String assetPath) async {
    if (!_azkarEnabled) return;
    await playSound(assetPath, volume: _azkarVolume);
  }

  /// Play Tasbih click sound
  Future<void> playTasbihClick() async {
    if (!_tasbihEnabled) return;
    await playSound('assets/sounds/tasbih/click.mp3', volume: _tasbihVolume);
  }

  /// Play Tasbih completion sound
  Future<void> playTasbihComplete() async {
    if (!_tasbihEnabled) return;
    await playSound('assets/sounds/tasbih/complete.mp3', volume: _tasbihVolume);
  }

  /// Play vibration pattern for tasbih
  Future<void> playTasbihVibration(int pattern) async {
    // Vibration handled by platform channel or haptic feedback
    // This is a placeholder for haptic feedback integration
    switch (pattern) {
      case 0:
        // No vibration
        break;
      case 1:
        // Light tap
        await HapticFeedback.lightImpact();
        break;
      case 2:
        // Medium tap
        await HapticFeedback.mediumImpact();
        break;
      case 3:
        // Heavy tap
        await HapticFeedback.heavyImpact();
        break;
      default:
        await HapticFeedback.lightImpact();
    }
  }

  /// Available adhan sounds
  static List<AdhanSound> getAvailableAdhans() {
    return [
      AdhanSound(
        id: 'makkah',
        name: 'Makkah (Masjid al-Haram)',
        nameUr: 'مکہ (مسجد الحرام)',
        assetPath: 'assets/sounds/adhan/adhan_makkah.mp3',
        duration: const Duration(minutes: 3, seconds: 30),
      ),
      AdhanSound(
        id: 'madinah',
        name: 'Madinah (Masjid an-Nabawi)',
        nameUr: 'مدینہ (مسجد النبوی)',
        assetPath: 'assets/sounds/adhan/adhan_madinah.mp3',
        duration: const Duration(minutes: 3, seconds: 45),
      ),
      AdhanSound(
        id: 'egyptian',
        name: 'Egyptian Style',
        nameUr: 'مصری انداز',
        assetPath: 'assets/sounds/adhan/adhan_egyptian.mp3',
        duration: const Duration(minutes: 2, seconds: 30),
      ),
      AdhanSound(
        id: 'turkish',
        name: 'Turkish Style',
        nameUr: 'ترکی انداز',
        assetPath: 'assets/sounds/adhan/adhan_turkish.mp3',
        duration: const Duration(minutes: 2, seconds: 45),
      ),
      AdhanSound(
        id: 'indonesian',
        name: 'Indonesian Style',
        nameUr: 'انڈونیشیائی انداز',
        assetPath: 'assets/sounds/adhan/adhan_indonesian.mp3',
        duration: const Duration(minutes: 3, seconds: 0),
      ),
    ];
  }

  /// Set selected adhan
  Future<void> setSelectedAdhan(String adhanId) async {
    final adhans = getAvailableAdhans();
    final adhan = adhans.firstWhere(
      (a) => a.id == adhanId,
      orElse: () => adhans.first,
    );
    await saveSettings(selectedAdhan: adhan.assetPath);
  }

  /// Test play a specific adhan
  Future<void> testPlayAdhan(String adhanId) async {
    final adhans = getAvailableAdhans();
    final adhan = adhans.firstWhere(
      (a) => a.id == adhanId,
      orElse: () => adhans.first,
    );
    await playSound(adhan.assetPath, volume: _adhanVolume);
  }

  /// Dispose resources
  void dispose() {
    _audioPlayer.dispose();
    _loopPlayer.dispose();
  }
}

/// Adhan sound model
class AdhanSound {
  final String id;
  final String name;
  final String nameUr;
  final String assetPath;
  final Duration duration;

  const AdhanSound({
    required this.id,
    required this.name,
    required this.nameUr,
    required this.assetPath,
    required this.duration,
  });
}