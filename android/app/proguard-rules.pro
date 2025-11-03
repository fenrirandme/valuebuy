# Flutter specific rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Supabase rules
-keep class com.supabase.** { *; }
-keep class io.supabase.** { *; }
-dontwarn com.supabase.**
-dontwarn io.supabase.**

# Google Sign-In rules
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.android.gms.common.** { *; }

# GetX rules
-keep class com.getx.** { *; }
-dontwarn com.getx.**

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep Parcelable classes
-keep class * implements android.os.Parcelable {
  public static final android.os.Parcelable$Creator *;
}

# Keep Serializable classes
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Keep R classes
-keep class **.R$* {
    public static <fields>;
}

# Keep enum classes
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Keep generic signatures
-keepattributes Signature

# Keep source file names for better debugging
-keepattributes SourceFile,LineNumberTable

# Keep annotations
-keepattributes *Annotation*

# Keep inner classes
-keepattributes InnerClasses

# Keep synthetic methods
-keepattributes SyntheticAccess

# Keep bridge methods
-keepattributes Bridge

# Keep exceptions
-keepattributes Exceptions

# Keep deprecated methods
-keepattributes Deprecated

# Keep native method names
-keepattributes NativeMethodNames

# Keep generic signatures
-keepattributes Signature

# Keep source file names
-keepattributes SourceFile,LineNumberTable

# Keep annotations
-keepattributes *Annotation*

# Keep inner classes
-keepattributes InnerClasses

# Keep synthetic methods
-keepattributes SyntheticAccess

# Keep bridge methods
-keepattributes Bridge

# Keep exceptions
-keepattributes Exceptions

# Keep deprecated methods
-keepattributes Deprecated

# Keep native method names
-keepattributes NativeMethodNames 