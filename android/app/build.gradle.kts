plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val qadaaStoreFile = System.getenv("QADAA_UPLOAD_STORE_FILE")
val qadaaStorePassword = System.getenv("QADAA_UPLOAD_STORE_PASSWORD")
val qadaaKeyAlias = System.getenv("QADAA_UPLOAD_KEY_ALIAS")
val qadaaKeyPassword = System.getenv("QADAA_UPLOAD_KEY_PASSWORD")
val signingValues = listOf(
    qadaaStoreFile,
    qadaaStorePassword,
    qadaaKeyAlias,
    qadaaKeyPassword,
)
val hasAnyQadaaUploadSigning = signingValues.any { !it.isNullOrBlank() }
val hasQadaaUploadSigning = signingValues.all { !it.isNullOrBlank() }
val allowDebugSigning = providers.gradleProperty("qadaaAllowDebugSigning").orNull == "true"
val requireProductionSigning = providers.gradleProperty("qadaaProductionSigning").orNull == "true"

if (hasAnyQadaaUploadSigning && !hasQadaaUploadSigning) {
    throw GradleException("QADAA_UPLOAD_* signing variables are partially configured.")
}
if (requireProductionSigning && !hasQadaaUploadSigning) {
    throw GradleException(
        "Production signing requested, but QADAA_UPLOAD_* environment variables are incomplete."
    )
}
if (!hasQadaaUploadSigning && !allowDebugSigning) {
    throw GradleException(
        "Release signing is required. Supply all QADAA_UPLOAD_* variables, "
            + "or explicitly allow a non-publishable CI debug signature."
    )
}

android {
    namespace = "com.qadaa.qadaa"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        multiDexEnabled = true
        applicationId = "com.qadaa.qadaa"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasQadaaUploadSigning) {
            create("qadaaUpload") {
                storeFile = file(qadaaStoreFile!!)
                storePassword = qadaaStorePassword
                keyAlias = qadaaKeyAlias
                keyPassword = qadaaKeyPassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasQadaaUploadSigning) {
                signingConfigs.getByName("qadaaUpload")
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
