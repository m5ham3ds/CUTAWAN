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

    // Keep Java bytecode aligned with the Android app's JVM 11 target.
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
}

dependencies {
    implementation("androidx.work:work-runtime-ktx:2.12.0")
}

// Explicitly align AGP 9 built-in Kotlin with the Java compile target.
kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
    }
}
