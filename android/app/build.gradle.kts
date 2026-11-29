plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties
import java.io.FileInputStream
import com.android.build.api.variant.FilterConfiguration
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

// CARGAR EL ARCHIVO key.properties (SOLO SI EXISTE)
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// GMS-free: geolocator_android is replaced in pubspec.yaml (dependency_overrides)
// by the copy without Google Play Services in packages/geolocator_android. The
// old `exclude` here did not reach the geolocator module and left GMS in the APK.

android {
    namespace = "com.oksigenia.oksigenia_sos"
    // 37, not Flutter 3.50.1's default 36: permission_handler 13 and
    // flutter_local_notifications 23 compile against it. targetSdk stays at
    // Flutter's (36): behaviour changes come only with targetSdk.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    defaultConfig {
        applicationId = "com.oksigenia.oksigenia_sos"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        getByName("release") {
            if (keystorePropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            }
            // Enabled per F-Droid maintainer request: R8 strips Flutter's unused
            // deferred-components classes and the dangling Play Core references the
            // scanner flags. Keep rules in proguard-rules.pro guard the safety chain.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

// Kotlin 2.4 dropped kotlinOptions { jvmTarget }: the same target, 1.8, set
// with the compilerOptions DSL.
kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.JVM_1_8
    }
}

// F-Droid versionCode scheme for Flutter split APKs (requested by the F-Droid
// maintainer): base versionCode * 10 + ABI index, instead of Flutter's default
// per-ABI offsets (+1000/+2000/+4000). Monotonic and unambiguous. With AGP 9
// the old variant API (applicationVariants, ApkVariantOutputImpl) is gone:
// the same scheme through androidComponents, from Flutter's base versionCode
// so whatever offset Flutter's plugin set first does not matter. F-Droid and
// IzzyOnDroid stop updating if these codes ever change: check them with
// `aapt dump badging` on the three split APKs (434001/2/3 for 4.3.4).
val abiCodes = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 3)
androidComponents {
    onVariants { variant ->
        variant.outputs.forEach { output ->
            val abi = output.filters.find { it.filterType == FilterConfiguration.FilterType.ABI }?.identifier
            val abiVersionCode = abiCodes[abi]
            if (abiVersionCode != null) {
                output.versionCode.set(flutter.versionCode * 10 + abiVersionCode)
            }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}