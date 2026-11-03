allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)
val flutterPackageRoot = rootProject.projectDir.parentFile

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// rive_native starts its setup script from its Gradle project directory unless
// the Flutter app root can be inferred from the build output path. Keep its
// working directory pinned to the Flutter package root after project setup.
gradle.projectsEvaluated {
    findProject(":rive_native")?.tasks?.named<org.gradle.api.tasks.Exec>("runRiveNativeSetup") {
        workingDir = flutterPackageRoot
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
