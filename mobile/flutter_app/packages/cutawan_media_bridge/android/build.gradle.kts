import com.android.build.api.dsl.LibraryExtension

group = "com.m5ham3ds.cutawan_media_bridge"
version = "1.0-SNAPSHOT"

plugins {
    id("com.android.library")
}

extensions.configure<LibraryExtension> {
    namespace = "com.m5ham3ds.cutawan_media_bridge"
    compileSdk = 36

    defaultConfig {
        minSdk = 26
    }

    // AGP 9 built-in Kotlin inherits its JVM target from Java targetCompatibility.
    // Keep Java and built-in Kotlin bytecode aligned with the app's JVM 11.
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
}
