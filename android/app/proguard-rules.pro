# ============================================================
# FLUTTER ENGINE - Keep everything Flutter needs
# ============================================================
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.embedding.engine.** { *; }
-keep class io.flutter.embedding.engine.dart.** { *; }
-keep class io.flutter.embedding.engine.plugins.** { *; }
-keep class io.flutter.embedding.engine.plugins.activity.** { *; }
-keep class io.flutter.embedding.engine.plugins.lifecycle.** { *; }
-keep class io.flutter.embedding.engine.plugins.shim.** { *; }
-keep class io.flutter.embedding.engine.renderer.** { *; }
-keep class io.flutter.embedding.engine.systemchannels.** { *; }
-keep class io.flutter.embedding.android.** { *; }
-keep class io.flutter.embedding.engine.loader.** { *; }

# Keep annotations
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod
-keepattributes RuntimeVisibleAnnotations
-keepattributes RuntimeVisibleParameterAnnotations

# Keep enums
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# ============================================================
# APP CODE - Keep all app classes
# ============================================================
-keep class com.deenoduniya.deen_o_duniya_planner.** { *; }

# ============================================================
# PLUGINS - Keep all plugin classes
# ============================================================
# SQFLite
-keep class com.tekartik.sqflite.** { *; }
-keep class com.tekartik.sqflite.* { *; }

# Flutter Local Notifications
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# Android Alarm Manager
-keep class com.androidalarmmanager.** { *; }

# Permission Handler
-keep class com.baseflow.permissionhandler.** { *; }

# JNI
-keep class io.flutter.plugins.jni.** { *; }

# File Picker
-keep class io.flutter.plugins.filepicker.** { *; }

# Shared Preferences
-keep class io.flutter.plugins.sharedpreferences.** { *; }

# Android Lifecycle
-keep class io.flutter.plugins.flutter_plugin_android_lifecycle.** { *; }

# Path Provider
-keep class io.flutter.plugins.pathprovider.** { *; }

# Device Info
-keep class io.flutter.plugins.deviceinfo.** { *; }

# Connectivity
-keep class io.flutter.plugins.connectivity.** { *; }

# Battery
-keep class io.flutter.plugins.battery.** { *; }

# Vibration
-keep class io.flutter.plugins.vibration.** { *; }

# Timezone
-keep class io.flutter.plugins.timezone.** { *; }

# ============================================================
# THIRD PARTY LIBRARIES
# ============================================================
# Timezone data (threetenbp)
-keep class org.threeten.bp.** { *; }
-keep class org.threeten.bp.zone.** { *; }
-keep class org.threeten.bp.format.** { *; }
-keep class org.threeten.bp.chrono.** { *; }
-keep class org.threeten.bp.temporal.** { *; }
-dontwarn org.threeten.bp.**

# UUID
-keep class java.util.UUID { *; }

# OkHttp
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-dontwarn okhttp3.**

# Kotlin
-keep class kotlin.** { *; }

# Kotlinx Coroutines
-keep class kotlinx.coroutines.** { *; }

# ============================================================
# ANDROID FRAMEWORK
# ============================================================
# SharedPreferences
-keep class android.content.SharedPreferences { *; }
-keep class android.content.SharedPreferences$Editor { *; }

# WorkManager (for background tasks)
-keep class androidx.work.** { *; }

# Room (if used)
-keep class androidx.room.** { *; }

# Core library desugaring
-dontwarn java.lang.invoke.MethodHandles
-dontwarn java.lang.invoke.MethodHandle

# ============================================================
# GOOGLE PLAY CORE (for dynamic features)
# ============================================================
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }

# ============================================================
# NATIVE METHODS & JNI
# ============================================================
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep JNI bridge classes
-keep class * implements io.flutter.plugin.common.PluginRegistry$Registrar { *; }

# ============================================================
# SERIALIZATION / REFLECTION
# ============================================================
# Keep classes that might be accessed via reflection
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName *;
}

# ============================================================
# MINIMIZATION - Don't shrink these
# ============================================================
# Flutter engine classes
-keep class io.flutter.** { *; }

# All app classes
-keep class com.deenoduniya.deen_o_duniya_planner.** { *; }