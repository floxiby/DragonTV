#!/usr/bin/env bash
set -euo pipefail
mkdir -p ~/.gradle/init.d
cat > ~/.gradle/init.d/central.gradle <<'GROOVY'
// Public Maven Central mirror operated by Google. Keep Google Maven first
// for Android components and the official plugin portal for Gradle-only plugins.
def mirror = 'https://maven-central.storage-download.googleapis.com/maven2/'
beforeSettings { settings ->
    settings.pluginManagement.repositories {
        google()
        maven { url = uri(mirror) }
        gradlePluginPortal()
    }
}
beforeProject { p ->
    p.buildscript.repositories {
        google()
        maven { url = uri(mirror) }
    }
    if (p.gradle.parent == null) {
        p.repositories {
            google()
            maven { url = uri(mirror) }
        }
    }
}
GROOVY
