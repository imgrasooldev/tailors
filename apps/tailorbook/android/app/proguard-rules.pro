# Flutter and its plugins ship their own consumer rules; add app-specific
# keep rules here only when a release build crashes on a missing class.

# flutter_local_notifications stores scheduled notifications with Gson.
-keep class com.dexterous.** { *; }
-keepattributes Signature
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken

# Play Core (deferred components) is referenced by the Flutter engine but not
# used by this app.
-dontwarn com.google.android.play.core.**
