allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val localAppData = System.getenv("LOCALAPPDATA")
val projectBuildDir: Directory =
    if (localAppData != null) {
        rootProject.layout.dir(
            providers.provider {
                rootProject.file(
                    "$localAppData/FlutterBuilds/${rootProject.projectDir.parentFile.name}",
                )
            },
        ).get()
    } else {
        rootProject.layout.buildDirectory
            .dir("../../build")
            .get()
    }
val newBuildDir: Directory = projectBuildDir
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
