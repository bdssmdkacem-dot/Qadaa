val qadaaStoreFile = System.getenv("QADAA_UPLOAD_STORE_FILE")
val qadaaStorePassword = System.getenv("QADAA_UPLOAD_STORE_PASSWORD")
val qadaaKeyAlias = System.getenv("QADAA_UPLOAD_KEY_ALIAS")
val qadaaKeyPassword = System.getenv("QADAA_UPLOAD_KEY_PASSWORD")
val hasQadaaUploadSigning = listOf(
    qadaaStoreFile,
    qadaaStorePassword,
    qadaaKeyAlias,
    qadaaKeyPassword,
).all { !it.isNullOrBlank() }
val requireQadaaProductionSigning =
    providers.gradleProperty("qadaaProductionSigning").orNull == "true"

if (requireQadaaProductionSigning && !hasQadaaUploadSigning) {
    throw GradleException(
        "Production signing requested, but QADAA_UPLOAD_* environment variables are incomplete."
    )
}

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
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
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.qadaa.qadaa"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("qadaaUpload") {
            if (hasQadaaUploadSigning) {
                storeFile = file(qadaaStoreFile!!)
                storePassword = qadaaStorePassword
                keyAlias = qadaaKeyAlias
                keyPassword = qadaaKeyPassword
            }
        }
    }

    buildTypes {
        release {
            // CI can build a non-publishable debug-signed APK. Production builds
            // must pass -PqadaaProductionSigning=true and all QADAA_UPLOAD_* secrets.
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
