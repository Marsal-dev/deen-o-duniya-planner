# Deen o Duniya Planner - Phase 1 Complete

## Project Structure
```
deen_o_duniya_planner/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── utils/
│   │   └── constants.dart                 # All constants, enums, Islamic events
│   ├── models/
│   │   ├── app_settings.dart              # App settings with persistence
│   │   └── routine.dart                   # Routine, tasks, templates models
│   ├── services/
│   │   ├── storage_service.dart           # SQLite + SharedPreferences
│   │   ├── notification_service.dart      # Local notifications
│   │   └── alarm_service.dart             # Exact alarms with Android Alarm Manager
│   ├── ui/
│   │   ├── theme/
│   │   │   └── app_theme.dart             # Green/Gold theme, dark mode, RTL
│   │   ├── screens/
│   │   │   ├── home_screen.dart           # Main dashboard with 5 tabs
│   │   │   ├── routine_planner_screen.dart # Daily routine builder
│   │   │   └── settings_screen.dart       # Complete settings
│   │   └── widgets/
│   │       ├── prayer_times_card.dart     # Prayer times with countdown
│   │       ├── today_routine_card.dart    # Today's tasks with actions
│   │       ├── islamic_date_card.dart     # Hijri + Gregorian dates
│   │       ├── quick_actions.dart         # 8 quick action buttons
│   │       ├── daily_ayah_hadith.dart     # Daily verse/hadith (placeholder)
│   │       └── task_editor_dialog.dart    # Full task editor
│   └── l10n/
│       ├── app_en.arb                     # English translations
│       ├── app_ur.arb                     # Urdu translations
│       ├── app_ur_IN.arb                  # Roman Urdu translations
│       └── l10n.yaml                      # Localization config
├── android/
│   ├── app/src/main/
│   │   ├── AndroidManifest.xml            # Full permissions
│   │   ├── kotlin/com/deenoduniya/planner/MainActivity.kt
│   │   └── res/xml/                       # File paths, backup rules
│   ├── build.gradle                       # Project gradle
│   ├── app/build.gradle                   # App gradle
│   └── settings.gradle
└── pubspec.yaml                           # Dependencies
```

## Features Implemented in Phase 1

### 1. Daily Routine Planning
- Morning planning notification at user-chosen time
- Three routine types: Continue yesterday, New routine, Weekday template
- Tasks at fixed times or relative to prayers (e.g., 20 min after Fajr)
- Mark tasks as Done, Skipped, or Later
- Reorder tasks with drag-and-drop
- Weekly templates for each weekday

### 2. Notifications & Alarms
- Four notification types: Full-screen alarm, Normal, Vibration only, Silent
- Custom ringtone or Azan sound
- Ring duration, snooze, pre-reminder
- Dismiss challenge: Question/answer or long press
- Exact alarms with `android_alarm_manager_plus`
- Full-screen intent for critical alarms
- Reschedule after reboot via boot receiver
- Permission handling: exact alarm, notification, battery optimization, full-screen intent

### 3. UI/Theme
- Green and golden theme (primary: #1B5E20, accent: #FFB300)
- Dark mode support
- Large font option (5 scales: 85% to 150%)
- RTL support for Urdu
- Three languages: English, Urdu (Nastaliq), Roman Urdu
- Material 3 design

### 4. Local Storage
- SQLite database for all data (routines, templates, prayer times, bookmarks, fasting, expenses, loans, counters, events)
- SharedPreferences for settings
- Backup/Restore to JSON file
- Offline-first, no server

### 5. Screens
- **Home**: Islamic date, prayer times with countdown, today's routine, daily ayah/hadith, quick actions
- **Routine**: List of past routines, create new
- **Prayers**: Placeholder for Phase 2
- **Ibadat**: Placeholder for Phase 3
- **More**: Worldly life, reports, backup (placeholders for later phases)
- **Settings**: Complete settings for all features

### 6. Localization
- 200+ translation keys
- English, Urdu (اردو), Roman Urdu
- Dynamic locale switching
- RTL layout for Urdu

---

## Setup Instructions (Roman Urdu)

### 1. Flutter Install Karein
```bash
# Windows par Flutter install karein
# https://flutter.dev/docs/get-started/install/windows

# Verify karein
flutter --version
flutter doctor
```

### 2. Project Clone/Extract Karein
```bash
cd deen_o_duniya_planner
```

### 3. Dependencies Install Karein
```bash
flutter pub get
```

### 4. Localization Generate Karein
```bash
flutter gen-l10n
```

### 5. Android Local Properties Set Karein
`android/local.properties` file mein apna Flutter SDK path dalein:
```properties
flutter.sdk=C:/flutter
flutter.versionCode=1
flutter.versionName=1.0.0
```

### 6. App Run Karein
```bash
# Debug mode
flutter run

# Release APK build
flutter build apk --release

# App Bundle (Play Store ke liye)
flutter build appbundle --release
```

### 7. Permissions Grant Karein (First Run Par)
App khulte hi ye permissions mangega:
- **Notifications** - Task/prayer alerts ke liye
- **Exact Alarms** - Waqt par alarm bajane ke liye
- **Full Screen Intent** - Full screen alarm dikhane ke liye
- **Battery Optimization** - Alarm reliably kaam kare is liye
- **Notification Policy Access** - Do not disturb mode mein bhi kaam kare

Settings screen mein "Permissions" button dab kar check/grant karein.

---

## Testing Checklist

### Basic App Launch
- [ ] App launches without crash
- [ ] Home screen shows with 5 bottom tabs
- [ ] Language selector works (English/Urdu/Roman Urdu)
- [ ] Theme switcher works (Light/Dark/System)
- [ ] Font size slider works
- [ ] RTL layout works for Urdu

### Routine Planning
- [ ] "New Routine" opens planner screen
- [ ] Can add task with fixed time
- [ ] Can add task relative to prayer (e.g., 20 min after Fajr)
- [ ] Task title/description in all 3 languages
- [ ] Notification settings per task
- [ ] Save routine persists after app restart
- [ ] "Continue Yesterday" copies yesterday's tasks
- [ ] "Weekday Template" loads saved template
- [ ] Drag-drop reorder works
- [ ] Delete task works

### Task Actions
- [ ] Mark Done shows checkmark, strikes through
- [ ] Skip shows red X
- [ ] Later reschedules with snooze
- [ ] Completed count updates correctly

### Notifications
- [ ] Task notification appears at scheduled time
- [ ] Pre-reminder fires X minutes before
- [ ] Snooze works (notification reappears)
- [ ] Full-screen alarm shows over lock screen
- [ ] Vibration-only doesn't make sound
- [ ] Silent shows in notification shade only
- [ ] Azan sound plays when selected
- [ ] Dismiss challenge (question) blocks dismiss until correct answer
- [ ] Dismiss challenge (long press) requires 3-second hold

### Alarms
- [ ] Exact alarm fires at correct time (even in doze mode)
- [ ] Full-screen intent shows alarm UI
- [ ] Boot receiver reschedules alarms after reboot
- [ ] Battery optimization exemption works

### Settings
- [ ] Calculation method dropdown works
- [ ] Asr method (Hanafi/Standard) works
- [ ] Prayer adjustments +/- minutes work
- [ ] Location latitude/longitude save
- [ ] Hijri adjustment +/- days work
- [ ] Morning planning time picker works
- [ ] Women's pause mode with start date/duration
- [ ] Silent during prayer toggle works
- [ ] Backup creates JSON file
- [ ] Restore shows file picker (placeholder)

### Data Persistence
- [ ] Routines saved to SQLite
- [ ] Templates saved to SQLite
- [ ] Settings saved to SharedPreferences
- [ ] App restart retains all data
- [ ] Backup file contains all tables
- [ ] Restore replaces data (when implemented)

### Edge Cases
- [ ] Empty routine state shows helpful message
- [ ] No yesterday routine shows toast
- [ ] No template for today shows toast
- [ ] Overdue tasks highlighted in red
- [ ] Prayer times show current/next with countdown
- [ ] Forbidden times info card displays
- [ ] Daily ayah/hadith shows placeholder with source note

---

## Known Limitations (Phase 1)

1. **Prayer Times**: Using mock times. Real calculation in Phase 2 with `hijri` package.
2. **Quran/Azkar/Tasbeeh**: Placeholder content. Real datasets in Phase 3.
3. **Fasting/Zakat**: UI placeholders. Implementation in Phase 3.
4. **Calendar**: Islamic events data loaded but calendar view in Phase 2.
5. **Worldly Features**: To-do, timer, water, exercise, sleep, medicine, expenses, loans - all placeholders for Phase 4.
6. **Reports/Widget**: Placeholders for Phase 4.
7. **File Picker**: Restore/import needs file_picker implementation.
8. **Ringtone Picker**: Custom ringtone selection needs system picker.
9. **Qibla Compass**: Needs sensor implementation in Phase 2.
10. **Women's Pause**: Only affects notifications, not prayer tracking fully.

---

## Next Phase (Phase 2) Preview

- Real prayer time calculation (adhan library, Hanafi Asr, Karachi method)
- Forbidden times calculation (sunrise, zawal, sunset)
- Qaza tracker
- Qibla compass
- Hijri calendar with moon sighting adjustment
- Islamic events calendar view
- Personal events with reminders

---

## Important Notes for Scholar Review

**ALL RELIGIOUS CONTENT IS PLACEHOLDER** - Source field included for review:

1. **Daily Ayah**: Surah Al-Imran 3:103 - Translation from Kanz-ul-Iman (Imam Ahmed Raza Khan)
2. **Prayer Names/Rakats**: Based on Bahar-e-Shariat and Fatawa Razawiyya (Hanafi, Barelvi)
3. **Forbidden Times**: Based on Hanafi fiqh (sunrise, zawal to kubra, sunset, no nafl after Fajr/Asr)
4. **Islamic Events**: Dates based on standard Hijri calendar, Urs dates per Barelvi tradition
5. **Calculation Method**: University of Islamic Sciences, Karachi (default)
6. **Asr Method**: Hanafi (shadow 2x) default

**REVIEW REQUIRED BY**: Qualified Sunni Hanafi Barelvi Aalim before Phase 3 release.