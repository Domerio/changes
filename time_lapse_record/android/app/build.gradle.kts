plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.timelapse.time_lapse_record"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.timelapse.time_lapse_record"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    afterEvaluate {
        val appExtension = extensions.findByType(com.android.build.api.dsl.ApplicationExtension::class.java)
        if (appExtension != null && appExtension.externalNativeBuild.cmake.path != null) {
            appExtension.externalNativeBuild.cmake.path = null
        }
    }
}

flutter {
    source = "../.."
}
