# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep annotations
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses

# Keep enums
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Don't obfuscate model classes that use reflection/serialization
-keep class com.deenoduniya.deen_o_duniya_planner.models.** { *; }

# Keep settings classes
-keep class com.deenoduniya.deen_o_duniya_planner.services.** { *; }

# Keep SQFLite classes
-keep class com.tekartik.sqflite.** { *; }

# Keep Flutter Local Notifications classes
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# Keep Android Alarm Manager classes
-keep class com.androidalarmmanager.** { *; }

# Keep Permission Handler classes
-keep class com.baseflow.permissionhandler.** { *; }

# Keep JNI classes
-keep class io.flutter.plugins.jni.** { *; }

# OkHttp
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-dontwarn okhttp3.**

# Kotlin
-keep class kotlin.** { *; }

# Java 8+ APIs (desugaring)
-dontwarn java.lang.invoke.MethodHandles
-dontwarn java.lang.invoke.MethodHandle

# Google Play Core Library (missing classes referenced by Flutter embedding)
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }