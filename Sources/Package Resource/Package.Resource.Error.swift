public import File_System

extension Package.Resource {

    public enum Error: Swift.Error {

        case bundle(missing: [File.Path])

        case file(missing: File.Path)

        case read(File.Path, File.System.Read.Full.Error)
    }
}

extension Package.Resource.Error: Swift.Equatable {}
