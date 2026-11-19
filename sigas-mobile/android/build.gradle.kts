import com.android.build.api.variant.LibraryAndroidComponentsExtension
import java.io.File
import java.util.Properties

val localProps = Properties().apply {
    val propsFile = rootProject.file("local.properties")
    if (propsFile.exists()) propsFile.inputStream().use { load(it) }
}
val sdkDirPath: String? = localProps.getProperty("sdk.dir") ?: System.getenv("ANDROID_HOME")
val validNdks: List<String> = sdkDirPath
    ?.let {
        File(it, "ndk").listFiles()?.filter { d ->
            d.isDirectory && File(d, "meta").isDirectory && File(d, "toolchains").isDirectory
        }?.map { d -> d.name }?.sortedDescending()
    }
    ?: emptyList()
val resolvedNdkVersion: String = validNdks.firstOrNull { it == "28.2.13676358" }
    ?: validNdks.firstOrNull()
    ?: "27.0.12077973"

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

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    pluginManager.withPlugin("com.android.library") {
        extensions.findByType(LibraryAndroidComponentsExtension::class.java)?.finalizeDsl { ext ->
            ext.ndkVersion = resolvedNdkVersion
        }
    }
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
