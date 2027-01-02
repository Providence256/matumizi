import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android Gradle plugin.
    id("dev.flutter.flutter-gradle-plugin")
}

// Same bytecode level as compileOptions above (Java 11).
kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11
    }
}

// Upload key for Google Play, kept out of git (see README, "Release").
// android/key.properties: storeFile, storePassword, keyAlias, keyPassword.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        keystorePropertiesFile.inputStream().use { load(it) }
    }
}

// The demo mode (--dart-define=DEMO=true, lib/main.dart) must touch nothing
// of Firebase. Flutter hands the --dart-define values to Gradle, base64
// encoded: in a demo build, Firebase no longer starts by itself before
// Dart (FirebaseInitProvider, see AndroidManifest.xml), so neither do
// Crashlytics, Sessions or Analytics.
val demoMode = (project.findProperty("dart-defines") as String?)
    ?.split(",")
    ?.any { String(Base64.getDecoder().decode(it)) == "DEMO=true" }
    ?: false

android {
    namespace = "app.matumizi"
    // Above Flutter's default (36): flutter_local_notifications 23 and
    // flutter_secure_storage 11 compile against API 37. Only the APIs the
    // app can call; the target (targetSdk) stays Flutter's.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        // Required by flutter_local_notifications (scheduled notifications).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Can never change once the app is on Google Play.
        applicationId = "app.matumizi"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["firebaseAutoStart"] = (!demoMode).toString()
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Never the debug key: without key.properties a release build
            // stops (see below) instead of producing an app Play would refuse.
            signingConfig = signingConfigs.findByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

flutter {
    source = "../.."
}

// A release build needs the upload key: fail early with a clear message.
gradle.taskGraph.whenReady {
    val buildsRelease = allTasks.any {
        it.project == project && it.name.contains("Release")
    }
    if (buildsRelease && !keystorePropertiesFile.exists()) {
        throw GradleException(
            "android/key.properties is missing: release builds must be signed " +
                "with the upload key (see README, \"Release\").",
        )
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Theme.AppCompat for the launch theme (fingerprint dialog on old Androids).
    implementation("androidx.appcompat:appcompat:1.7.1")
}
