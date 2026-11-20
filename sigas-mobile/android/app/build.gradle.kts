import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val localProps = Properties().apply {
    val propsFile = rootProject.file("local.properties")
    if (propsFile.exists()) propsFile.inputStream().use { load(it) }
}
val sdkDirPath: String? = localProps.getProperty("sdk.dir") ?: System.getenv("ANDROID_HOME")
val installedNdks: List<String> = sdkDirPath
    ?.let {
        File(it, "ndk").listFiles()?.filter { d ->
            d.isDirectory && File(d, "meta").isDirectory && File(d, "toolchains").isDirectory
        }?.map { d -> d.name }?.sortedDescending()
    }
    ?: emptyList()
val resolvedNdkVersion: String = installedNdks.firstOrNull { it == "28.2.13676358" }
    ?: installedNdks.firstOrNull()
    ?: "27.0.12077973"

android {
    namespace = "com.sigas.app"
    compileSdk = 37
    ndkVersion = resolvedNdkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    val releaseKeystoreFile = file("sigas_release.jks")
    val hasReleaseKeystore = releaseKeystoreFile.exists()

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = releaseKeystoreFile
                storePassword = "sigaspassword123"
                keyAlias = "sigas_key"
                keyPassword = "sigaspassword123"
                enableV1Signing = true
                enableV2Signing = true
                enableV3Signing = true
            }
        }
    }

    defaultConfig {
        applicationId = "com.sigas.app"
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = 34
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
