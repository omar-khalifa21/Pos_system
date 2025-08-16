// android/build.gradle.kts
import org.gradle.api.tasks.Delete
import org.gradle.api.file.Directory

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

/*
 * Keep your custom top-level build dir mapping (preserves original behavior).
 * This moves subproject build output into the parent build folder (as you had it).
 */
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

/*
 * Preserve original ordering intent: evaluate :app early.
 */
subprojects {
    project.evaluationDependsOn(":app")
}

/*
 * NOTE: Attempting to disable plugin test tasks from within Kotlin DSL caused
 * brittle compile-time errors in your environment (closure vs lambda issues).
 * To keep this file stable and portable, we do NOT try to mutate test tasks here.
 * Instead we will skip tests via the Gradle CLI when building (commands shown below).
 */

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
