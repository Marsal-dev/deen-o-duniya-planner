import 'dart:math' as math;
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/app_settings.dart';

/// Prayer times calculation using Umm al-Qura method (Muslim World League)
/// Based on astronomical calculations for sun position
class PrayerTimesService {
  static bool _timezoneInitialized = false;

  /// Initialize timezone database
  static void initialize() {
    if (!_timezoneInitialized) {
      tz_data.initializeTimeZones();
      _timezoneInitialized = true;
    }
  }

  /// Calculate all prayer times for a given date and location
  static PrayerTimes calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double timezoneOffset, // in hours
    required AppSettings settings,
  }) {
    initialize();

    // Get calculation parameters from settings
    final params = _getCalculationParams(settings);

    // Julian day for the date at noon UTC
    final julianDay = _getJulianDay(date, timezoneOffset);

    // Solar coordinates
    final solar = _calculateSolarCoordinates(julianDay);

    // Equation of time and declination
    final eqTime = solar.equationOfTime;
    final decl = solar.declination;

    // Calculate prayer times
    final noon = _calculateNoon(timezoneOffset, longitude, eqTime);

    // Fajr and Isha use angle-based calculation
    final fajr = _calculateTwilight(noon, decl, latitude, params.fajrAngle, true);
    final sunrise = _calculateTwilight(noon, decl, latitude, -0.833, true);
    final dhuhr = noon + _minutesToHours(params.dhuhrMinutes);
    final asr = _calculateAsr(noon, decl, latitude, params.asrMethod);
    final maghrib = _calculateTwilight(noon, decl, latitude, -0.833, false) + _minutesToHours(params.maghribMinutes);

    // Special handling for Umm al-Qura: Isha is 90 minutes after Maghrib
    double isha;
    if (params.ishaAngle < 0) {
      // Umm al-Qura method: Isha = Maghrib + 90 minutes
      isha = maghrib + 1.5; // 90 minutes = 1.5 hours
    } else {
      isha = _calculateTwilight(noon, decl, latitude, params.ishaAngle, false);
    }

    // Apply manual adjustments
    return PrayerTimes(
      fajr: _applyAdjustment(fajr, settings.prayerAdjustments['Fajr'] ?? 0),
      sunrise: _applyAdjustment(sunrise, settings.prayerAdjustments['Sunrise'] ?? 0),
      dhuhr: _applyAdjustment(dhuhr, settings.prayerAdjustments['Dhuhr'] ?? 0),
      asr: _applyAdjustment(asr, settings.prayerAdjustments['Asr'] ?? 0),
      maghrib: _applyAdjustment(maghrib, settings.prayerAdjustments['Maghrib'] ?? 0),
      isha: _applyAdjustment(isha, settings.prayerAdjustments['Isha'] ?? 0),
      date: date,
      location: Location(latitude: latitude, longitude: longitude, timezoneOffset: timezoneOffset),
    );
  }

  /// Get calculation parameters based on method and settings
  static _CalculationParams _getCalculationParams(AppSettings settings) {
    // Default: Muslim World League parameters
    double fajrAngle = 18.0;
    double ishaAngle = 17.0;
    int asrMethod = _parseAsrMethod(settings.asrMethod); // 0 = Standard (Shafi), 1 = Hanafi
    int dhuhrMinutes = 0;
    int maghribMinutes = 2; // 2 minutes after sunset

    // Adjust based on calculation method
    switch (settings.calculationMethod) {
      case 'mwl':
      case 'muslim_world_league':
        fajrAngle = 18.0;
        ishaAngle = 17.0;
        break;
      case 'egypt':
      case 'egyptian':
        fajrAngle = 19.5;
        ishaAngle = 17.5;
        break;
      case 'karachi':
        fajrAngle = 18.0;
        ishaAngle = 18.0;
        break;
      case 'makkah':
      case 'umm_al_qura':
        fajrAngle = 18.5;
        // Isha: 90 minutes after Maghrib in Umm al-Qura
        ishaAngle = -1.0; // Special marker for time-based Isha
        break;
      case 'dubai':
        fajrAngle = 18.2;
        ishaAngle = 18.2;
        break;
      case 'qatar':
        fajrAngle = 18.0;
        ishaAngle = 18.0;
        break;
      case 'kuwait':
        fajrAngle = 18.0;
        ishaAngle = 17.5;
        break;
      case 'moonsighting_committee':
        fajrAngle = 18.0;
        ishaAngle = 18.0;
        break;
      case 'singapore':
        fajrAngle = 20.0;
        ishaAngle = 18.0;
        break;
      case 'turkey':
        fajrAngle = 18.0;
        ishaAngle = 17.0;
        break;
      case 'tehran':
        fajrAngle = 17.7;
        ishaAngle = 14.0;
        break;
      case 'isna':
        fajrAngle = 15.0;
        ishaAngle = 15.0;
        break;
      case 'north_america':
        fajrAngle = 15.0;
        ishaAngle = 15.0;
        break;
      case 'jafari':
        fajrAngle = 16.0;
        ishaAngle = 14.0;
        break;
    }

    return _CalculationParams(
      fajrAngle: fajrAngle,
      ishaAngle: ishaAngle,
      asrMethod: asrMethod,
      dhuhrMinutes: dhuhrMinutes,
      maghribMinutes: maghribMinutes,
    );
  }

  static int _parseAsrMethod(String method) {
    return method == 'hanafi' ? 1 : 0;
  }

  /// Calculate Julian Day for a given date at noon UTC
  static double _getJulianDay(DateTime date, double timezoneOffset) {
    final year = date.year;
    final month = date.month;
    final day = date.day;

    int a = (14 - month) ~/ 12;
    int y = year + 4800 - a;
    int m = month + 12 * a - 3;

    double jd = day + ((153 * m + 2) ~/ 5) + 365 * y + (y ~/ 4) - (y ~/ 100) + (y ~/ 400) - 32045;
    // Add fraction for noon UTC (0.5) and adjust for timezone
    jd += 0.5 - timezoneOffset / 24.0;

    return jd;
  }

  /// Calculate solar coordinates (declination and equation of time)
  static _SolarCoordinates _calculateSolarCoordinates(double jd) {
    // Days since J2000.0
    final n = jd - 2451545.0;

    // Mean longitude of the sun
    final L = (280.460 + 0.9856474 * n) % 360.0;

    // Mean anomaly of the sun
    final g = (357.528 + 0.9856003 * n) % 360.0;
    final gRad = _degToRad(g);

    // Ecliptic longitude
    final lambda = L + 1.915 * math.sin(gRad) + 0.020 * math.sin(2 * gRad);
    final lambdaRad = _degToRad(lambda % 360.0);

    // Obliquity of the ecliptic
    final epsilon = 23.439 - 0.0000004 * n;
    final epsilonRad = _degToRad(epsilon);

    // Right ascension
    final alpha = math.atan2(math.cos(epsilonRad) * math.sin(lambdaRad), math.cos(lambdaRad));
    final alphaDeg = _radToDeg(alpha);

    // Declination
    final delta = math.asin(math.sin(epsilonRad) * math.sin(lambdaRad));
    final deltaDeg = _radToDeg(delta);

    // Equation of time (in minutes)
    final eqTime = 4.0 * (L - alphaDeg);

    return _SolarCoordinates(
      declination: deltaDeg,
      equationOfTime: eqTime,
      rightAscension: alphaDeg,
    );
  }

  /// Calculate solar noon
  static double _calculateNoon(double timezoneOffset, double longitude, double eqTime) {
    // Solar noon in local time (hours)
    double noon = 12.0 + (longitude / 15.0) - timezoneOffset - (eqTime / 60.0);
    return noon;
  }

  /// Calculate twilight times (Fajr, Sunrise, Maghrib, Isha)
  static double _calculateTwilight(
    double noon,
    double declination,
    double latitude,
    double angle,
    bool isMorning,
  ) {
    final latRad = _degToRad(latitude);
    final decRad = _degToRad(declination);
    final angleRad = _degToRad(angle);

    // Hour angle
    final cosH = (math.sin(angleRad) - math.sin(latRad) * math.sin(decRad)) /
        (math.cos(latRad) * math.cos(decRad));

    // Check for polar regions
    if (cosH >= 1.0) return isMorning ? 0.0 : 24.0;
    if (cosH <= -1.0) return isMorning ? 12.0 : 12.0;

    final hourAngle = math.acos(cosH.clamp(-1.0, 1.0));
    final hourAngleDeg = _radToDeg(hourAngle);

    // Convert to hours
    final hours = hourAngleDeg / 15.0;

    if (isMorning) {
      return noon - hours;
    } else {
      return noon + hours;
    }
  }

  /// Calculate Asr time based on shadow length
  static double _calculateAsr(
    double noon,
    double declination,
    double latitude,
    int asrMethod,
  ) {
    // Asr shadow factor: 1 = Standard (Shafi), 2 = Hanafi
    final shadowFactor = asrMethod == 1 ? 2.0 : 1.0;

    final latRad = _degToRad(latitude);
    final decRad = _degToRad(declination);

    // Tangent of solar altitude at Asr
    // tan(angle) = 1 / (shadowFactor + tan(|lat - dec|))
    final latDecDiff = (latitude - declination).abs();
    final tanLatDec = math.tan(_degToRad(latDecDiff));
    final tanAngle = 1.0 / (shadowFactor + tanLatDec);
    final angle = math.atan(tanAngle);
    final angleDeg = _radToDeg(angle);

    // Calculate hour angle for this altitude
    final cosH = (math.sin(_degToRad(angleDeg)) - math.sin(latRad) * math.sin(decRad)) /
        (math.cos(latRad) * math.cos(decRad));

    if (cosH >= 1.0) return noon + 3.0; // Fallback
    if (cosH <= -1.0) return noon + 6.0; // Fallback

    final hourAngle = math.acos(cosH.clamp(-1.0, 1.0));
    final hourAngleDeg = _radToDeg(hourAngle);

    return noon + (hourAngleDeg / 15.0);
  }

  /// Apply manual minute adjustment
  static DateTime _applyAdjustment(double hours, int minutes) {
    final baseDate = DateTime(2000, 1, 1);
    final totalMinutes = (hours * 60).round() + minutes;
    return baseDate.add(Duration(minutes: totalMinutes));
  }

  static double _minutesToHours(int minutes) => minutes / 60.0;
  static double _degToRad(double deg) => deg * math.pi / 180.0;
  static double _radToDeg(double rad) => rad * 180.0 / math.pi;

  /// Get current prayer and next prayer
  static PrayerInfo getCurrentPrayer(PrayerTimes times, DateTime now) {
    final prayers = [
      PrayerInfo(name: 'Fajr', time: times.fajr, rakats: 2, type: PrayerType.fard, arabic: 'فجر'),
      PrayerInfo(name: 'Sunrise', time: times.sunrise, rakats: 0, type: PrayerType.nafl, arabic: 'شروق'),
      PrayerInfo(name: 'Dhuhr', time: times.dhuhr, rakats: 4, type: PrayerType.fard, arabic: 'ظهر'),
      PrayerInfo(name: 'Asr', time: times.asr, rakats: 4, type: PrayerType.fard, arabic: 'عصر'),
      PrayerInfo(name: 'Maghrib', time: times.maghrib, rakats: 3, type: PrayerType.fard, arabic: 'مغرب'),
      PrayerInfo(name: 'Isha', time: times.isha, rakats: 4, type: PrayerType.fard, arabic: 'عشاء'),
    ];

    PrayerInfo? current;
    PrayerInfo? next;

    for (final prayer in prayers) {
      if (now.isAfter(prayer.time) || now.isAtSameMomentAs(prayer.time)) {
        current = prayer;
      } else if (next == null) {
        next = prayer;
      }
    }

    // If no current (before Fajr), current is Isha of previous day
    if (current == null) {
      current = PrayerInfo(
        name: 'Isha',
        time: times.isha.subtract(const Duration(days: 1)),
        rakats: 4,
        type: PrayerType.fard,
        arabic: 'عشاء',
      );
    }

    // If no next (after Isha), next is Fajr of next day
    if (next == null) {
      next = PrayerInfo(
        name: 'Fajr',
        time: times.fajr.add(const Duration(days: 1)),
        rakats: 2,
        type: PrayerType.fard,
        arabic: 'فجر',
      );
    }

    return current!; // next is available separately if needed
  }

  static int _getRakats(String name) {
    switch (name) {
      case 'Fajr': return 2;
      case 'Dhuhr': return 4;
      case 'Asr': return 4;
      case 'Maghrib': return 3;
      case 'Isha': return 4;
      default: return 0;
    }
  }

  static PrayerType _getPrayerType(String name) {
    switch (name) {
      case 'Fajr':
      case 'Dhuhr':
      case 'Asr':
      case 'Maghrib':
      case 'Isha':
        return PrayerType.fard;
      default:
        return PrayerType.nafl;
    }
  }

  /// Get Sunnah prayers for a given prayer
  static List<SunnahPrayer> getSunnahPrayers(String prayerName) {
    switch (prayerName) {
      case 'Fajr':
        return [
          SunnahPrayer(name: 'Sunnah Mu\'akkadah', rakats: 2, before: true, arabic: 'سنة مؤكدة'),
        ];
      case 'Dhuhr':
        return [
          SunnahPrayer(name: 'Sunnah Mu\'akkadah (before)', rakats: 4, before: true, arabic: 'سنة مؤكدة قبلية'),
          SunnahPrayer(name: 'Sunnah Mu\'akkadah (after)', rakats: 2, before: false, arabic: 'سنة مؤكدة بعدية'),
        ];
      case 'Asr':
        return [
          SunnahPrayer(name: 'Sunnah Ghair Mu\'akkadah', rakats: 4, before: true, arabic: 'سنة غير مؤكدة'),
        ];
      case 'Maghrib':
        return [
          SunnahPrayer(name: 'Sunnah Mu\'akkadah', rakats: 2, before: false, arabic: 'سنة مؤكدة'),
        ];
      case 'Isha':
        return [
          SunnahPrayer(name: 'Sunnah Mu\'akkadah', rakats: 2, before: false, arabic: 'سنة مؤكدة'),
          SunnahPrayer(name: 'Witr', rakats: 3, before: false, arabic: 'وتر'),
        ];
      default:
        return [];
    }
  }
}

/// Prayer times result
class PrayerTimes {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime date;
  final Location location;

  PrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
    required this.location,
  });

  /// Get all prayers as a list for easy iteration
  List<PrayerInfo> get allPrayers => [
    PrayerInfo(name: 'Fajr', time: fajr, rakats: 2, type: PrayerType.fard, arabic: 'فجر'),
    PrayerInfo(name: 'Sunrise', time: sunrise, rakats: 0, type: PrayerType.nafl, arabic: 'شروق'),
    PrayerInfo(name: 'Dhuhr', time: dhuhr, rakats: 4, type: PrayerType.fard, arabic: 'ظهر'),
    PrayerInfo(name: 'Asr', time: asr, rakats: 4, type: PrayerType.fard, arabic: 'عصر'),
    PrayerInfo(name: 'Maghrib', time: maghrib, rakats: 3, type: PrayerType.fard, arabic: 'مغرب'),
    PrayerInfo(name: 'Isha', time: isha, rakats: 4, type: PrayerType.fard, arabic: 'عشاء'),
  ];

  /// Get only Fard prayers
  List<PrayerInfo> get fardPrayers => allPrayers.where((p) => p.type == PrayerType.fard).toList();
}

/// Individual prayer info
class PrayerInfo {
  final String name;
  final DateTime time;
  final int rakats;
  final PrayerType type;
  final String? arabic;

  PrayerInfo({
    required this.name,
    required this.time,
    required this.rakats,
    required this.type,
    this.arabic,
  });

  String get formattedTime {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Duration get timeUntil => time.difference(DateTime.now());
}

/// Location info
class Location {
  final double latitude;
  final double longitude;
  final double timezoneOffset;

  Location({
    required this.latitude,
    required this.longitude,
    required this.timezoneOffset,
  });
}

/// Prayer type enum
enum PrayerType { fard, wajib, sunnah, nafl }

/// Sunnah prayer info
class SunnahPrayer {
  final String name;
  final int rakats;
  final bool before; // true = before fard, false = after fard
  final String arabic;

  SunnahPrayer({
    required this.name,
    required this.rakats,
    required this.before,
    required this.arabic,
  });
}

/// Calculation parameters
class _CalculationParams {
  final double fajrAngle;
  final double ishaAngle;
  final int asrMethod;
  final int dhuhrMinutes;
  final int maghribMinutes;

  _CalculationParams({
    required this.fajrAngle,
    required this.ishaAngle,
    required this.asrMethod,
    required this.dhuhrMinutes,
    required this.maghribMinutes,
  });
}

/// Solar coordinates
class _SolarCoordinates {
  final double declination;
  final double equationOfTime;
  final double rightAscension;

  _SolarCoordinates({
    required this.declination,
    required this.equationOfTime,
    required this.rightAscension,
  });
}

/// Qibla direction calculation
class QiblaService {
  static const double kaabaLat = 21.4225;
  static const double kaabaLng = 39.8262;

  /// Calculate Qibla direction from a location
  static double calculateDirection(double latitude, double longitude) {
    final lat1 = _degToRad(latitude);
    final lng1 = _degToRad(longitude);
    final lat2 = _degToRad(kaabaLat);
    final lng2 = _degToRad(kaabaLng);

    final deltaLng = lng2 - lng1;

    final y = math.sin(deltaLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(deltaLng);

    final bearing = math.atan2(y, x);
    final bearingDeg = _radToDeg(bearing);

    return (bearingDeg + 360) % 360;
  }

  /// Calculate distance to Kaaba in kilometers
  static double calculateDistance(double latitude, double longitude) {
    const double earthRadius = 6371.0; // km

    final lat1 = _degToRad(latitude);
    final lng1 = _degToRad(longitude);
    final lat2 = _degToRad(kaabaLat);
    final lng2 = _degToRad(kaabaLng);

    final deltaLat = lat2 - lat1;
    final deltaLng = lng2 - lng1;

    final a = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(lat1) * math.cos(lat2) *
            math.sin(deltaLng / 2) * math.sin(deltaLng / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  static double _degToRad(double deg) => deg * math.pi / 180.0;
  static double _radToDeg(double rad) => rad * 180.0 / math.pi;
}