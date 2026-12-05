# OkHttp 3.12 and Conscrypt look these up by reflection.
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn org.conscrypt.**
-dontwarn javax.annotation.**
-dontwarn org.codehaus.mojo.animal_sniffer.**
-keep class org.conscrypt.** { *; }
-keepnames class okhttp3.internal.platform.** { *; }
