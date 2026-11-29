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

    // 👇 FIX PARA PLUGINS ANTIGUOS (background_sms) 👇
    // IMPORTANTE: Este bloque debe estar ANTES de 'evaluationDependsOn'
    afterEvaluate {
        // Verificamos si es un proyecto Android
        if (extensions.findByName("android") != null) {
            val android = extensions.findByName("android")
            if (android != null) {
                try {
                    // Usamos reflexión para acceder a 'namespace' (propiedad moderna)
                    // sin romper la compilación si la clase no existe en el classpath del script
                    val getNamespace = android.javaClass.getMethod("getNamespace")
                    val currentNamespace = getNamespace.invoke(android)
                    
                    // Si el namespace es nulo (típico de plugins viejos como background_sms)
                    if (currentNamespace == null) {
                        val setNamespace = android.javaClass.getMethod("setNamespace", String::class.java)
                        // Usamos el 'group' del proyecto como namespace (ej: com.babariviere.sms)
                        val newNamespace = group.toString()
                        setNamespace.invoke(android, newNamespace)
                        println("Oksigenia Fix: Namespace '$newNamespace' inyectado para el módulo '${name}'")
                    }
                } catch (e: Exception) {
                    // Si falla la reflexión, ignoramos silenciosamente
                }
            }
        }
    }
}

// another_telephony 0.4.1 compiles its Kotlin for JVM 1.8 and leaves Java at
// AGP's default, which AGP 9 raised from 1.8 to 11; Kotlin 2.4 refuses the
// mismatch. Its Java goes back to 1.8, as AGP 8 built it. Before the
// evaluationDependsOn below, which evaluates the plugins.
findProject(":another_telephony")?.run {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.api.dsl.LibraryExtension> {
            compileOptions {
                sourceCompatibility = JavaVersion.VERSION_1_8
                targetCompatibility = JavaVersion.VERSION_1_8
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}