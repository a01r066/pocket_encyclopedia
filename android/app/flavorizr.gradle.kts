import com.android.build.gradle.AppExtension

val android = project.extensions.getByType(AppExtension::class.java)

android.apply {
    flavorDimensions("flavor-type")

    productFlavors {
        create("dev") {
            dimension = "flavor-type"
            applicationId = "com.pocketencyclopedia.app.dev"
            resValue(type = "string", name = "app_name", value = "Encyclopedia Dev")
        }
        create("prod") {
            dimension = "flavor-type"
            applicationId = "com.pocketencyclopedia.app"
            resValue(type = "string", name = "app_name", value = "Pocket Encyclopedia")
        }
    }

    buildFeatures.resValues = true
}