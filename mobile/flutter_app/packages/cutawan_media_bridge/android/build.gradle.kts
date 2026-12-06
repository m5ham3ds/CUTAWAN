group = "com.m5ham3ds.cutawan_media_bridge"
version = "1.0-SNAPSHOT"

plugins {
    id("com.android.library")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.m5ham3ds.cutawan_media_bridge"
    compileSdk = 36

    defaultConfig {
        minSdk = 26
    }

    // Match the generated app module's Java 11 bytecode target. Without an
    // explicit Kotlin target, newer JDKs can default Kotlin to 25 and Gradle
    // rejects the Java/Kotlin compile task pair.
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }
}
