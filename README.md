# package-resource

Find a SwiftPM target's resource folder and read its files as bytes, without Foundation.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/package-resource", branch: "main")`
- `.product(name: "Package Resource", package: "package-resource")`

## Products

- `Package Resource` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Laws

- `Package.Resource.Bundle(package:target:)` finds the folder SwiftPM builds for the resources of target T of package P, both names as written, spaces kept. It starts from the image that holds the caller's code, which `#dsohandle` names and POSIX.1-2024's `dladdr` gives the path of: the executable, a shared library, or a test bundle. A test runs inside the toolchain's test runner, so the running executable is never used.
- The image's path is made absolute and resolved. The folder looked in is the one that holds the image or, when the image is inside an `.xctest` bundle, the one that holds the outermost `.xctest` bundle: SwiftPM's build products folder.
- In that folder the bundle's root is the first of these that is a folder: `P_T.bundle/Contents/Resources` (macOS), `P_T.bundle` (iOS and the other Apple platforms, and Swift Build on Linux, with the files at its top), `P_T.resources` (SwiftPM's native build system on Linux, with the files at its top). These places were read from builds on Linux with both build systems.
- `.copy("Folder")` keeps the folder inside the root, so its files are read as `Folder/name`; `.process` puts the files at the root.
- When no place is a folder, `Package.Resource.Error.bundle(missing:)` lists the places looked at, in order; it is empty when no image holds the address or its path cannot be resolved, and always on Windows.
- `bytes(at:)` reads the file at a path relative to the root, subfolders allowed, and gives all its bytes. A path with nothing at it gives `.file(missing:)` with the full path; a file that is there and cannot be read, a folder included, gives `.read` with the path and the file system's error.
- The library target does not import Foundation.
- The generated `.gitignore` admits only `*.swift` under `Tests/`, so a test resource must be a `.swift` file; `.copy` keeps SwiftPM from compiling it.
