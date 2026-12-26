plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.nexushub.oxide"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.nexushub.oxide"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }
}
