allprojects {
    repositories {
        google()
        mavenCentral()
        maven(url = "https://mirror-flutter.runflare.com")
        maven(url = "https://maven.aliyun.com/repository/google")
        maven(url = "https://mirrors.cloud.tencent.com/nexus/repository/maven-public")
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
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
subprojects {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.gradle.LibraryExtension> {
            buildToolsVersion = "36.0.0"
        }
    }
}
