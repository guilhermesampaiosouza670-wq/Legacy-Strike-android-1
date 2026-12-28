# ECOS DE SANTA BRUMA

Unity 6.3 LTS / URP retro survival-horror project for Android.

The complete Unity source is stored in `ecos-de-santa-bruma-source.tar.gz`. The GitHub Actions workflows extract the archive into `PSX_Survival_Horror_3D/`, validate the assets, and (when manually started) build an Android APK with GameCI.

## Workflows

- **Static project validation** runs on pushes and pull requests.
- **Build Android APK** is started manually from Actions or by pushing a `v*` tag.

## Unity license

Configure the repository Actions secrets `UNITY_LICENSE`, `UNITY_EMAIL`, and `UNITY_PASSWORD` according to GameCI's documented Unity license setup. Never commit license files or credentials.

## Current project status

The source archive includes the generated project tools and campaign builder. The Unity Editor must generate the scenes and pass its structural audit inside the Android build. A successful static check is not the same as a successful Unity build or real-device test.
