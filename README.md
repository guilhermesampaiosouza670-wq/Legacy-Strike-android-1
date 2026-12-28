# ECOS DE SANTA BRUMA

Unity 6.3 LTS / URP retro survival-horror project for Android.

## One required upload

The GitHub Actions workflows are configured, but the source archive still needs to be uploaded to this repository. Download `ECOS_DE_SANTA_BRUMA_SOURCE.tar.gz` from the ChatGPT conversation, then use **Add file → Upload files** and commit it to the `main` branch with the exact filename:

`ecos-de-santa-bruma-source.tar.gz`

The workflows extract this archive into `PSX_Survival_Horror_3D/`. Do not extract it manually and do not rename it.

## Workflows

- **Static project validation** runs on pushes and pull requests after the archive is present.
- **Build Android APK** is started manually from Actions or by pushing a `v*` tag.

## Unity license

Before starting the Android build, configure the repository Actions secrets `UNITY_LICENSE`, `UNITY_EMAIL`, and `UNITY_PASSWORD` according to GameCI's documented Unity license setup. Never commit license files or credentials.

## Current project status

The source archive contains the generated project tools and campaign builder. The Unity Editor must generate the scenes and pass its structural audit during the Android build. A successful static check is not the same as a successful Unity build or real-device test. No APK is available until the Unity workflow completes successfully.
