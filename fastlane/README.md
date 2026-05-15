fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## iOS

### ios validate_release

```sh
[bundle exec] fastlane ios validate_release
```

Validate the iOS release build without signing or upload

### ios metadata

```sh
[bundle exec] fastlane ios metadata
```

Upload metadata and screenshots only

### ios release

```sh
[bundle exec] fastlane ios release
```

Build, upload, and optionally submit the iOS app

### ios upload_existing

```sh
[bundle exec] fastlane ios upload_existing
```

Upload an already-built IPA with metadata and screenshots

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
