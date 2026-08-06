# Flutter Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }

# Isar Rules
-keep class dev.isar.** { *; }
-keep class io.realm.transformer.** { *; }

# Google Generative AI (Gemini) Rules
-keep class com.google.ai.client.generativeai.** { *; }

# Google Play Core Deferred Components Warning Suppression
-dontwarn com.google.android.play.core.**

