# package-resource

Use this package when code built by SwiftPM must read a file that its target declares as a resource, and the code must not import Foundation. It finds the folder that SwiftPM builds for a target's resources, on Apple platforms and on Linux, and reads a file in it as bytes, through file-system. It takes the place of `Bundle.module` for code that only reads its resources. Start from `Package.Resource`.

## State

The package holds its namespace only. The reader is not written yet.
