# Flutter Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Hive Rules (if needed for reflection, though Hive usually uses generated adapters)
-keep class com.example.kiddo.data.models.** { *; }
-keep class com.misty.kiddo.data.models.** { *; }

# Keep GSON/JSON serializable classes if you use them
-keepattributes Signature
-keepattributes *Annotation*
-keep class sun.misc.Unsafe { *; }
-keep class com.google.gson.stream.** { *; }
