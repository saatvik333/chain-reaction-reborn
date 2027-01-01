plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val signingEnv = listOf("KEYSTORE_PATH", "KEYSTORE_PASSWORD", "KEY_ALIAS", "KEY_PASSWORD")
    .associateWith { System.getenv(it).orEmpty() }
val hasReleaseSigning = signingEnv.values.all { it.isNotBlank() }

android {
    namespace = "xyz.saatvik.chain_reaction_reborn"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "xyz.saatvik.chain_reaction_reborn"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (hasReleaseSigning) {
                storeFile = file(signingEnv.getValue("KEYSTORE_PATH"))
                storePassword = signingEnv.getValue("KEYSTORE_PASSWORD")
                keyAlias = signingEnv.getValue("KEY_ALIAS")
                keyPassword = signingEnv.getValue("KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Without the full signing environment, local release builds fall
            // back to the debug key; CI release builds fail instead.
            signingConfig = signingConfigs.getByName(if (hasReleaseSigning) "release" else "debug")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

if (!hasReleaseSigning && System.getenv("CI") != null) {
    gradle.taskGraph.whenReady {
        if (allTasks.any { it.path.startsWith("${project.path}:") && it.name.contains("Release") }) {
            throw GradleException(
                "Release signing is incomplete: set ${signingEnv.keys.joinToString()} to build a release on CI.",
            )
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