# Keep Play Core classes (required for deferred components)
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# OkHttp
-keep class okhttp3.** { *; }
-dontwarn okhttp3.**

# Flutter MethodChannel / Engine
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.embedding.engine.** { *; }

# Keep ZEGO Express SDK (important for release mode)
-keep class im.zego.** { *; }
-keep class com.zego.** { *; }
-dontwarn im.zego.**
-dontwarn com.zego.**

# Keep Flutter GeneratedPluginRegistrant
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# Prevent obfuscation of annotations used by Flutter and plugins
-keepattributes *Annotation*
