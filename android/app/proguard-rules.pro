# Flutter embedding and plugins
-keep class io.flutter.** { *; }
-dontwarn io.flutter.embedding.**

# Firebase / Google Play services keep their own consumer rules; these cover
# reflection used by Crashlytics stack traces.
-keepattributes SourceFile,LineNumberTable,*Annotation*,Signature
-keep public class * extends java.lang.Exception

# Play Core is referenced by the Flutter engine for deferred components only.
-dontwarn com.google.android.play.core.**
