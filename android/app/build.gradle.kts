import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Applied below, only when google-services.json is present.
    id("com.google.gms.google-services") apply false
    // Add the Performance Monitoring Gradle plugin
    id("com.google.firebase.firebase-perf")
}

// FlutterFire / google-services is applied ONLY when the Firebase config file
// actually exists. `google-services.json` is gitignored (injected per build,
// like the iOS GoogleService-Info.plist), and the plugin HARD-FAILS the whole
// Android build when the file is absent — which is exactly why the app ran on
// iOS but not Android. Applying it conditionally means Android builds with or
// without Firebase; push notifications light up automatically once the file is
// dropped into android/app/. (Firebase.initializeApp() is already try/caught.)
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

// Release signing: android/key.properties (gitignored) points at the upload
// keystore — see docs/RELEASE.md. Without it, release builds fall back to the
// debug key so local `flutter run --release` still works; such a build is
// rejected by Google Play, which is the intended guard.
val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

android {
    namespace = "com.raqimo.app"
    compileSdk = maxOf(37, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Required by flutter_local_notifications (uses java.time on older APIs).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.raqimo.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        // Google Play requires 36 for updates since 31 Aug 2026.
        targetSdk = maxOf(36, flutter.targetSdkVersion)
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/stories/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Fallback app label for builds that don't specify a flavor.
        // Flavors override this via their own manifestPlaceholders.
        manifestPlaceholders["app_label"] = "Raqimo"
    }

    // ── Flavors ──────────────────────────────────────────────────────────────
    // Two flavors: `dev` (daily development) and `prod` (store / release).
    // Usage:
    //   flutter run   --flavor dev  --dart-define-from-file=dart_defines.local.json
    //   flutter run   --flavor prod --dart-define-from-file=dart_defines.prod.json
    //   flutter build apk --flavor dev  --dart-define-from-file=dart_defines.local.json
    //   flutter build apk --flavor prod --dart-define-from-file=dart_defines.prod.json
    //   flutter build appbundle --flavor prod --dart-define-from-file=dart_defines.prod.json
    flavorDimensions += "environment"

    productFlavors {
        create("dev") {
            dimension = "environment"
            // Side-loadable alongside the prod app; ".dev" suffix makes both
            // installable at the same time on one device.
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            manifestPlaceholders["app_label"] = "Raqimo Dev"
        }
        create("prod") {
            dimension = "environment"
            // No suffix — identical to the default applicationId "com.raqimo.app".
            manifestPlaceholders["app_label"] = "Raqimo"
        }
    }

    signingConfigs {
        if (keystoreProperties.containsKey("storeFile")) {
            create("release") {
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }

    packaging {
        // Store native .so files uncompressed so the OS can mmap them directly.
        // Required for 16 KB page-size support (Android 15+, mandatory for
        // Google Play updates targeting API 36 on 16 KB devices).
        jniLibs {
            useLegacyPackaging = false
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Core library desugaring runtime — required by flutter_local_notifications.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
        // Import the BoM for the Firebase platform
    implementation(platform("com.google.firebase:firebase-bom:34.19.0"))

    // Add the dependency for the Performance Monitoring library
    // When using the BoM, you don't specify versions in Firebase library dependencies
    implementation("com.google.firebase:firebase-perf")

    // Scans an employee's papers to a PDF; the scanner itself lives in Play services.
    implementation("com.google.android.gms:play-services-mlkit-document-scanner:16.0.0")

    // Videos for Reels and Stories: made smaller on the phone (the same version as
    // video_player's), and uploaded by Android itself so a locked phone does not stop it.
    implementation("androidx.media3:media3-transformer:1.9.2")
    implementation("androidx.media3:media3-effect:1.9.2")
    implementation("androidx.work:work-runtime:2.12.0")
}
