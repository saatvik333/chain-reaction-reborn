# Flutter specific rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.engine.** { *; }
-keep class io.flutter.embedding.android.** { *; }

# Keep all generated code
-keep class *.**.g.dart { *; }
-keep class *.**.freezed.dart { *; }
-keep class *.**.g.dart { *; }

# Riverpod
-keep class dev.fluttercommunity.riverpod.** { *; }
-keep class dev.fluttercommunity.riverpod_generator.** { *; }

# Keep serialization
-keep class *.**.json_serializable { *; }

# Keep all annotations
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses
-keepattributes Signature

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep all Flutter/Dart classes
-keep class io.flutter.** { *; }
-keep class dart.** { *; }

# In-app billing
-keep class com.android.vending.billing.** { *; }
-keep class com.android.billingclient.** { *; }

# Shared preferences
-keep class androidx.datastore.** { *; }
-keep class android.content.SharedPreferences { *; }

# Window manager
-keep class io.github.window_manager.** { *; }

# Vibration
-keep class io.flutter.plugins.vibration.** { *; }

# URL launcher
-keep class io.flutter.plugins.urllauncher.** { *; }

# UUID
-keep class com.baseflow.uuid.** { *; }

# Device info
-keep class io.flutter.plugins.deviceinfo.** { *; }

# Play Core - missing classes during minify
-dontwarn com.google.android.play.core.tasks.**
-keep class com.google.android.play.core.tasks.** { *; }

# Suppress warnings for missing classes
-dontwarn io.flutter.embedding.engine.deferredcomponents.**