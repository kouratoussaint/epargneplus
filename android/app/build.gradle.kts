import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Clé de publication (jamais versionnée), par ordre de priorité :
// 1. variables d'environnement EPARGNE_KEYSTORE_PATH / EPARGNE_KEYSTORE_PASSWORD / EPARGNE_KEY_ALIAS
//    (+ EPARGNE_KEY_PASSWORD, sinon le mot de passe du magasin) — CI et poste de publication ;
// 2. android/key.properties (storeFile, storePassword, keyAlias, keyPassword).
// Sans clé, la release est signée avec la clé de debug : usage de test uniquement, et la chaîne
// de mise à jour intégrée refusera ces APK (empreinte du signataire différente).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
val envStorePath: String? = System.getenv("EPARGNE_KEYSTORE_PATH")
val releaseStoreFile: String? = envStorePath ?: keystoreProperties.getProperty("storeFile")
val releaseStorePassword: String? = System.getenv("EPARGNE_KEYSTORE_PASSWORD") ?: keystoreProperties.getProperty("storePassword")
val releaseKeyAlias: String? = System.getenv("EPARGNE_KEY_ALIAS") ?: keystoreProperties.getProperty("keyAlias")
val releaseKeyPassword: String? =
    System.getenv("EPARGNE_KEY_PASSWORD") ?: keystoreProperties.getProperty("keyPassword") ?: releaseStorePassword
val hasReleaseKey = releaseStoreFile != null && releaseStorePassword != null && releaseKeyAlias != null

// ABI demandées par l'outil Flutter (-Ptarget-platform=android-arm64,...). Sans filtre, les plugins ajoutent leurs
// bibliothèques natives pour toutes les ABI : un APK « 32 bits » contiendrait alors un dossier arm64-v8a sans moteur
// Flutter et planterait au lancement sur un téléphone 64 bits.
val abiByPlatform = mapOf("android-arm" to "armeabi-v7a", "android-arm64" to "arm64-v8a", "android-x64" to "x86_64")
val targetAbis: List<String> =
    (findProperty("target-platform") as String?)?.split(",")?.mapNotNull { abiByPlatform[it.trim()] } ?: emptyList()

android {
    namespace = "com.fasosoft.epargneplus"
    // flutter_local_notifications 23 compile contre l’API 37 (rétrocompatible) ; targetSdk reste celui de Flutter.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Identifiant retenu par le porteur du projet (définitif après la première publication Play).
        applicationId = "com.fasosoft.epargneplus"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        if (targetAbis.isNotEmpty()) {
            ndk {
                abiFilters.clear()
                abiFilters.addAll(targetAbis)
            }
        }
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
                storeFile = file(releaseStoreFile!!)
                storePassword = releaseStorePassword
            }
        }
    }

    // Deux distributions :
    // - github : APK diffusé par les Releases GitHub, avec mise à jour intégrée (Internet + installation) ;
    // - play   : Google Play, hors ligne, sans auto-mise à jour (interdite par le règlement Play : le Store met à jour).
    flavorDimensions += "distribution"
    productFlavors {
        create("github") {
            dimension = "distribution"
            isDefault = true
        }
        create("play") {
            dimension = "distribution"
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKey) signingConfigs.getByName("release") else signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // FileProvider pour transmettre l'APK téléchargé à l'installateur système (variante github).
    implementation("androidx.core:core:1.13.1")
}

flutter {
    source = "../.."
}
