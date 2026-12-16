public import File_System

extension Package.Resource {

    public enum Error: Swift.Error, Sendable {

        case bundle(missing: [File.Path])

        case file(missing: File.Path)

        case read(File.Path, File.System.Read.Full.Error)
    }
}
