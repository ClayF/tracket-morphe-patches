rootProject.name = "tracket-morphe-patches"

pluginManagement {
    repositories {
        gradlePluginPortal()
        google()
        // Morphe publishes the patches Gradle plugin here. GitHub Packages always needs
        // authentication, even for public packages: export GITHUB_ACTOR + GITHUB_TOKEN.
        maven {
            name = "GitHubPackages"
            url = uri("https://maven.pkg.github.com/MorpheApp/registry")
            credentials {
                username = providers.gradleProperty("gpr.user").orNull ?: System.getenv("GITHUB_ACTOR")
                password = providers.gradleProperty("gpr.key").orNull ?: System.getenv("GITHUB_TOKEN")
            }
        }
        maven { url = uri("https://jitpack.io") }
    }
}

plugins {
    id("app.morphe.patches") version "2.1.2"
}
