# Flutter & SIGAS Android Release R8 / ProGuard Keep Rules

# Keep CameraX initialization, providers, config, and reflection classes used at runtime
-keep class androidx.camera.** { *; }
-keep interface androidx.camera.** { *; }
-keepclassmembers class * implements androidx.camera.core.CameraXConfig$Provider {
    <init>();
    public androidx.camera.core.CameraXConfig getCameraXConfig();
}
-keepclassmembers class androidx.camera.camera2.Camera2Config$DefaultProvider {
    <init>();
    public androidx.camera.core.CameraXConfig getCameraXConfig();
}

# Keep mobile_scanner Android plugin & callbacks
-keep class dev.steenbakker.mobile_scanner.** { *; }

# Keep Google ML Kit & Barhopper barcode scanning classes (prevent R8 full-mode stripping)
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_barcode.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_common.** { *; }
-keep class com.google.android.libraries.barhopper.** { *; }
-keep class com.google.photos.** { *; }

# Keep Google Play Services / Auth & Firebase reflection classes
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.firebase.** { *; }
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class dev.fluttercommunity.plus.share.** { *; }

-keepclassmembers class * extends java.lang.Enum {
    <fields>;
    public static **[] values();
    public static ** valueOf(java.lang.String);
}
