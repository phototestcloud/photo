allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    afterEvaluate {
        if (!plugins.hasPlugin("com.android.library")) return@afterEvaluate

        extensions.findByName("android")?.let { androidExtension ->
            val minCompileSdk = 33
            val androidMethods = androidExtension.javaClass.methods

            val compileSdkGetter = androidMethods.find {
                it.name == "getCompileSdk" && it.parameterCount == 0
            }
            val compileSdkVersionGetter = androidMethods.find {
                it.name == "getCompileSdkVersion" && it.parameterCount == 0
            }
            val compileSdkSetter = androidMethods.find {
                it.name == "setCompileSdk" && it.parameterCount == 1
            }
            val compileSdkVersionSetter = androidMethods.find {
                it.name == "setCompileSdkVersion" && it.parameterCount == 1
            }

            val currentCompileSdk = when (
                val compileSdkValue = compileSdkGetter?.invoke(androidExtension)
                    ?: compileSdkVersionGetter?.invoke(androidExtension)
            ) {
                is Int -> compileSdkValue
                is String -> compileSdkValue.removePrefix("android-").toIntOrNull()
                else -> null
            }

            if (currentCompileSdk == null || currentCompileSdk < minCompileSdk) {
                when {
                    compileSdkSetter != null -> compileSdkSetter.invoke(androidExtension, minCompileSdk)
                    compileSdkVersionSetter != null -> {
                        val parameterType = compileSdkVersionSetter.parameterTypes.firstOrNull()
                        val compileSdkArg: Any = if (parameterType == String::class.java) {
                            "android-$minCompileSdk"
                        } else {
                            minCompileSdk
                        }
                        compileSdkVersionSetter.invoke(androidExtension, compileSdkArg)
                    }
                }
            }

            val namespaceGetter = androidMethods.find {
                it.name == "getNamespace" && it.parameterCount == 0
            }
            val namespaceSetter = androidMethods.find {
                it.name == "setNamespace" &&
                    it.parameterCount == 1 &&
                    it.parameterTypes[0] == String::class.java
            }

            if (namespaceGetter != null && namespaceSetter != null) {
                val currentNamespace = namespaceGetter.invoke(androidExtension) as? String
                if (currentNamespace.isNullOrBlank()) {
                    val fallbackNamespace = project.group
                        .toString()
                        .takeIf { it.isNotBlank() && it.contains(".") }
                        ?: "dev.flutter.${project.name.replace("-", "_")}"
                    namespaceSetter.invoke(androidExtension, fallbackNamespace)
                }
            }
        }
    }
}

subprojects {
    if (name == "image_gallery_saver") {
        tasks.configureEach {
            val kotlinOptions = javaClass.methods
                .find { it.name == "getKotlinOptions" && it.parameterCount == 0 }
                ?.invoke(this)

            kotlinOptions?.javaClass?.methods
                ?.find { it.name == "setJvmTarget" && it.parameterCount == 1 }
                ?.invoke(kotlinOptions, "1.8")
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
