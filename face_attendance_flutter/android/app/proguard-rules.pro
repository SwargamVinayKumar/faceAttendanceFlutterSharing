# Keep GetX core classes
-keep class com.kbyai.facesdk_plugin.** { *; }
-keep class com.kbyai.facesdk.** { *; }
-keep class io.fotoapparat.** { *; }

# Keep GetX-related classes
-keep class com.getcapacitor.** { *; }
-keep class com.getx.** { *; }
-keep class com.github.getx.** { *; }



# Keep all annotations
-keepattributes *Annotation*

# Prevent warnings
-dontwarn com.kbyai.facesdk.**
-dontwarn io.fotoapparat.**
-dontwarn com.getx.**
-dontwarn com.github.getx.**

-keepdirectories lib/armeabi-v7a/
-keepdirectories lib/arm64-v8a/
-keepdirectories lib/x86/
-keepdirectories lib/x86_64/