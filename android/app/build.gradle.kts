import java.io.File
import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

var dartEnvironmentVariables = mutableMapOf("publish" to false)

if (project.hasProperty("dart-defines")) {
    dartEnvironmentVariables.putAll(
            (project.property("dart-defines") as String).split(',').associate { entry ->
                val pair = String(Base64.getDecoder().decode(entry)).split('=')
                pair.first() to (pair.last() == "true")
            }
    )
}

android {
    namespace = "com.wmimo.app"
    compileSdkVersion = "android-35"
    buildToolsVersion = "36.0.0"
    ndkVersion = "28.2.13676358"

    val isFdroidBuild = gradle.startParameter.taskNames.any {
        it.contains("fdroid", ignoreCase = true)
    } || project.hasProperty("fdroid") || System.getenv("FDROID_BUILD") == "true"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions { jvmTarget = JavaVersion.VERSION_17.toString() }

    defaultConfig {
        applicationId = "com.wmimo.app"
        minSdk = 26
        targetSdk = 35
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "distribution"
    productFlavors {
        create("standard") {
            dimension = "distribution"
        }
        create("fdroid") {
            dimension = "distribution"
        }
    }

    dependenciesInfo {
        // Disables dependency metadata when building APKs (required for IzzyOnDroid / F-Droid).
        includeInApk = false
        // Disables dependency metadata when building Android App Bundles.
        includeInBundle = false
    }

    val keystoreProps = Properties()
    val keystoreFile = rootProject.file("key.properties")
    var releaseKeyFile: java.io.File? = null

    if (!isFdroidBuild) {
        if (keystoreFile.exists()) {
            try {
                keystoreFile.inputStream().use { keystoreProps.load(it) }
                val storeFilePath = keystoreProps.getProperty("storeFile.release")
                if (storeFilePath != null) {
                    val candidate = if (rootProject.file(storeFilePath).exists()) {
                        rootProject.file(storeFilePath)
                    } else if (file(storeFilePath).exists()) {
                        file(storeFilePath)
                    } else {
                        null
                    }
                    if (candidate != null) {
                        releaseKeyFile = candidate
                    }
                }
            } catch (_: Exception) {}
        }
        if (releaseKeyFile == null) {
            val fallbackKey = file("wmimo.release.keystore")
            if (fallbackKey.exists()) {
                releaseKeyFile = fallbackKey
                val envStorePass = System.getenv("WMIMO_KEYSTORE_PASSWORD") ?: "wmimo"
                val envKeyPass = System.getenv("WMIMO_KEY_PASSWORD") ?: "wmimo"
                val envKeyAlias = System.getenv("WMIMO_KEY_ALIAS") ?: "wmimo"
                keystoreProps.setProperty("storePassword.release", envStorePass)
                keystoreProps.setProperty("keyPassword.release", envKeyPass)
                keystoreProps.setProperty("keyAlias.release", envKeyAlias)
            }
        }
    }

    signingConfigs {
        if (!isFdroidBuild && releaseKeyFile != null) {
            create("release") {
                storeFile = releaseKeyFile
                storePassword = keystoreProps.getProperty("storePassword.release", "wmimo")
                keyAlias = keystoreProps.getProperty("keyAlias.release", "wmimo")
                keyPassword = keystoreProps.getProperty("keyPassword.release", "wmimo")
            }
        }
    }

    buildTypes {
        named("debug") { ndk { abiFilters += listOf("armeabi-v7a", "arm64-v8a", "x86_64", "x86") } }
        named("profile") {
            signingConfig = if (isFdroidBuild) null else (signingConfigs.findByName("release") ?: signingConfigs.getByName("debug"))
            ndk { abiFilters += listOf("armeabi-v7a", "arm64-v8a", "x86_64", "x86") }
        }
        named("release") {
            signingConfig = if (isFdroidBuild) null else (signingConfigs.findByName("release") ?: signingConfigs.getByName("debug"))
            ndk {
                abiFilters.clear()
                abiFilters += listOf("armeabi-v7a", "arm64-v8a", "x86_64")
            }
        }
    }
    splits {
        abi {
            isEnable = true
            isUniversalApk = true
            reset()
            include("armeabi-v7a", "arm64-v8a", "x86_64")
        }
    }
    sourceSets {
        getByName("main") {
            jniLibs.srcDirs("src/main/jniLibs")
        }
    }
    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }
}

flutter { source = "../.." }

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.browser:browser:1.8.0")
}

configurations.configureEach {
    resolutionStrategy.force(
            "androidx.browser:browser:1.8.0",
            "androidx.core:core:1.15.0",
            "androidx.core:core-ktx:1.15.0",
            "androidx.activity:activity:1.9.3",
            "androidx.activity:activity-ktx:1.9.3",
    )
}
