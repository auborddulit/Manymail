import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing, in this order:
//
// 1. Environment variables, set by the GitHub Actions build
//    (.github/workflows/fabrication.yml) from the repository's Secrets:
//    MAILGYVER_KEYSTORE (path), MAILGYVER_KEYSTORE_PASSWORD,
//    MAILGYVER_KEY_ALIAS, MAILGYVER_KEY_PASSWORD (optional if the same).
// 2. android/key.properties (gitignored), for a local signed build:
//      storeFile=/path/to/mailgyver.jks   <- forward slashes, see below
//      storePassword=...
//      keyAlias=...
//      keyPassword=...                    <- optional if the same
// 3. Neither: the release build is signed with the debug key, so a trial
//    APK still installs. It cannot replace an app signed with the real key.
//
// MAILGYVER_UNSIGNED=true produces an unsigned APK instead, which is what an
// F-Droid recipe needs: F-Droid signs the APK itself.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        keystorePropertiesFile.inputStream().use { load(it) }
    }
}
// A .properties file treats a backslash as an escape character, so a Windows
// path written as D:\Keys\x.jks loads as D:Keysx.jks with no error at all.
// Normalise the separators, and resolve anything relative against the
// repository root rather than app/.
fun resolveKeystore(raw: String): File {
    val path = raw.trim().replace('\\', '/')
    val file = File(path)
    return if (file.isAbsolute) file else rootProject.file("../$path")
}

fun setting(env: String, property: String): String? =
    System.getenv(env)?.takeIf { it.isNotBlank() }
        ?: keystoreProperties.getProperty(property)?.takeIf { it.isNotBlank() }

val storeFileSetting: String? = setting("MAILGYVER_KEYSTORE", "storeFile")
val storePasswordSetting: String? = setting("MAILGYVER_KEYSTORE_PASSWORD", "storePassword")
val releaseKeystore: File? = storeFileSetting?.let { resolveKeystore(it) }
val hasReleaseKeystore = releaseKeystore?.exists() == true
val forceUnsigned = System.getenv("MAILGYVER_UNSIGNED")?.lowercase() == "true"

// Naming a keystore that is not there is always a mistake worth stopping for.
// Falling through to the debug key would produce something that looks like a
// release build.
if (storeFileSetting != null && !hasReleaseKeystore) {
    throw GradleException(
        "MailGyver: the release keystore does not exist.\n" +
            "  storeFile = $storeFileSetting\n" +
            "  resolved  = ${releaseKeystore?.absolutePath}\n" +
            "In key.properties, use forward slashes: a backslash is an escape character."
    )
}

android {
    namespace = "io.github.auborddulit.mailgyver"
    // 37 since receive_sharing_intent needed it; kept after replacing that
    // plugin, as it changes nothing at runtime (targetSdk). Android 17 is
    // published as the platform package "android-37.0", but AGP turns a bare
    // `compileSdk = 37` into the lookup hash "android-37". Where the platform
    // was installed beforehand that still resolves; where Gradle installs it
    // mid-build, as on a fresh CI or F-Droid build server, the build fails with
    // "Failed to find target with hash string 'android-37'". The minor level
    // makes AGP ask for "android-37.0" and fixes it everywhere.
    compileSdk = 37
    compileSdkMinor = 0

    // ndkVersion is deliberately not set: Flutter's plugin supplies its own
    // (28.2.13676358 for Flutter 3.47.4), which is what compiles SQLite and the
    // jni library. Setting it here makes Gradle try to auto-install the NDK
    // through the deprecated sdkmanager shim, which crashes on current
    // cmdline-tools. Install it through Android Studio instead.

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // By default AGP writes a list of the app's dependencies into the APK's
    // signing block, encrypted with a key only Google holds. It is an opaque
    // blob in every signed APK, F-Droid asks apps to turn it off, and it would
    // break a reproducible-build comparison against F-Droid's own build.
    //
    // The App Bundle keeps it: Play Console reads it to flag known-vulnerable
    // SDK versions, and it never reaches a device from there.
    dependenciesInfo {
        includeInApk = false
        includeInBundle = true
    }

    defaultConfig {
        applicationId = "io.github.auborddulit.mailgyver"
        // flutter.minSdkVersion is 24, above this app's floor of 23
        // (flutter_secure_storage's Keystore backend and local_auth).
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = releaseKeystore
                storePassword = storePasswordSetting
                keyAlias = setting("MAILGYVER_KEY_ALIAS", "keyAlias")
                // A PKCS12 keystore cannot hold a separate key password, so an
                // absent key password means "the same as the keystore's".
                keyPassword = setting("MAILGYVER_KEY_PASSWORD", "keyPassword")
                    ?: storePasswordSetting
            }
        }
    }

    buildTypes {
        release {
            signingConfig = when {
                forceUnsigned -> null
                hasReleaseKeystore -> signingConfigs.getByName("release")
                else -> signingConfigs.getByName("debug")
            }

            // Shrink and obfuscate. The rules file keeps the reflective bits
            // the plugins rely on.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

// Say which one this is, so a trial build is never mistaken for a release.
logger.lifecycle(
    when {
        forceUnsigned -> "MailGyver: MAILGYVER_UNSIGNED=true — the release APK is UNSIGNED."
        hasReleaseKeystore -> "MailGyver: the release APK is signed with the release key."
        else -> "MailGyver: no release key — the release APK is signed with the debug key."
    }
)

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
