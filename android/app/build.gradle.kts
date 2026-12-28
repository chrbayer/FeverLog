import java.io.FileInputStream
import java.util.Properties

// Written by build_android.sh and deleted again afterwards, so the signing
// secrets never live in the repo.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        FileInputStream(keystorePropertiesFile).use { load(it) }
    }
}

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.chrbayer.feverlog"
    // flutter_local_notifications asks for at least 37.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    // Fixed, not flutter.ndkVersion: build_android.sh hands the same NDK to
    // the SQLite build hook, which would otherwise take the newest installed
    // one, and the F-Droid recipe names it too. One compiler for every native
    // library on every machine, or the release and F-Droid's build differ.
    ndkVersion = "28.2.13676358"

    compileOptions {
        // java.time on old devices, for flutter_local_notifications
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.chrbayer.feverlog"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = "FeverLog"
    }

    // F-Droid rejects the encrypted dependency list meant for Google Play.
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        // A separate app next to the real one: development never touches the
        // real measurements.
        debug {
            applicationIdSuffix = ".dev"
            manifestPlaceholders["appLabel"] = "FeverLog Dev"
        }
        release {
            // Unsigned without the release key, and so not installable. A
            // fallback to the debug key would produce an app that can later
            // only be replaced by uninstalling it, measurements included.
            signingConfig = signingConfigs.findByName("release")
        }
    }
}

// Version codes for APKs split by ABI (`flutter build apk --split-per-abi`).
//
// F-Droid builds one APK per ABI and expects versionCode * 10 plus a digit per
// ABI: 10000 becomes 100001, 100002 and 100003. Its client picks the highest
// code a device can run, so the digits climb with capability. Flutter would
// put abi * 1000 in front instead; the property turns that off. The universal
// APK has no ABI filter and keeps the plain code from pubspec.yaml.
extra["force-version-code-ignoring-abi"] = "true"

val abiDigits = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 3)

@Suppress("DEPRECATION")
(extensions.getByName("android") as com.android.build.gradle.AppExtension)
    .applicationVariants.all {
        val baseCode = versionCode
        outputs.all {
            val output = this as com.android.build.gradle.api.ApkVariantOutput
            val abi = output.getFilter(com.android.build.VariantOutput.FilterType.ABI)
            val digit = abiDigits[abi] ?: return@all
            output.versionCodeOverride = baseCode * 10 + digit
        }
    }

// Native libraries that plugins compile from C (libdartjni.so from
// package:jni) must come out byte for byte the same on every machine, or
// F-Droid's reproducible build rejects the release. The NDK links with
// --build-id=sha1, a hash over the unstripped library whose debug info holds
// absolute paths such as the NDK's location; the stripped library keeps the
// ID. Turning it off removes those bytes. SQLite gets the same flag through
// its build hook in pubspec.yaml.
rootProject.subprojects {
    plugins.withId("com.android.library") {
        @Suppress("DEPRECATION")
        (extensions.getByName("android") as com.android.build.gradle.LibraryExtension)
            .defaultConfig.externalNativeBuild.cmake
            .arguments("-DCMAKE_SHARED_LINKER_FLAGS=-Wl,--build-id=none")
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
