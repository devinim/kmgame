# Keep Flutter embedding and plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep sqflite plugin classes
-keep class com.tekartik.sqflite.** { *; }

-dontwarn io.flutter.embedding.**
-dontwarn javax.annotation.**
