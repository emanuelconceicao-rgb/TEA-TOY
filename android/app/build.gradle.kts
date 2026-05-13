plugins {
    id("com.android.application")
    id("kotlin-android")
    // O plugin do Flutter
    id("dev.flutter.flutter-gradle-plugin")
    // PLUGIN DO GOOGLE SERVICES (Adicionado aqui)
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.tea_toy"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.tea_toy"
        minSdk = flutter.minSdkVersion // Firebase exige no mínimo 21 ou flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // Ativa o MultiDex para evitar erros de limite de métodos do Firebase
        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Importa o Firebase BoM (Bill of Materials)
    implementation(platform("com.google.firebase:firebase-bom:33.1.0"))

    // Adiciona as bibliotecas para Analytics e Firestore (Banco de dados)
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-firestore")
}
