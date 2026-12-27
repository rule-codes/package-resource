public import File_System
public import Package

#if canImport(Darwin) || canImport(Glibc) || canImport(Musl)
    internal import Kernel_Loader
    internal import String
#endif

extension Package.Resource {

    public struct Bundle: Sendable {

        public let root: File.Path
    }
}

extension Package.Resource.Bundle {

    @unsafe
    public init(
        package: Package.Name,
        target: Package.Target.Name,
        image: UnsafeRawPointer = #dsohandle
    ) throws(Package.Resource.Error) {
        guard let folder = unsafe Self.folder(holding: image) else {
            throw .bundle(missing: [])
        }
        let places = Self.places(in: folder, named: package.underlying + "_" + target.underlying)
        for place in places where File.System.Stat.isDirectory(at: place) {
            self.root = place
            return
        }
        throw .bundle(missing: places)
    }

    public func bytes(at path: File.Path) throws(Package.Resource.Error) -> [Byte] {
        let file = root.appending(path)
        do throws(File.System.Read.Full.Error) {
            return try File.System.Read.Full.bytes(at: file)
        } catch {
            if error.isNotFound {
                throw .file(missing: file)
            }
            throw .read(file, error)
        }
    }
}

extension Package.Resource.Bundle {

    private static func places(in folder: File.Path, named name: Swift.String) -> [File.Path] {
        let candidates = [name + ".bundle/Contents/Resources", name + ".bundle", name + ".resources"]
        var places: [File.Path] = []
        places.reserveCapacity(candidates.count)
        for candidate in candidates {
            do throws(Path.Error) {
                places.append(folder.appending(try File.Path(validating: candidate)))
            } catch {
                continue
            }
        }
        return places
    }

    private static func folder(holding address: UnsafeRawPointer) -> File.Path? {
        #if canImport(Darwin) || canImport(Glibc) || canImport(Musl)
            guard let text = unsafe Loader.Image.path(containing: address) else {
                return nil
            }
            let image: File.Path
            do throws(File.System.Canonical.Error) {
                image = try File.System.Canonical.resolve(File.Path(text.span))
            } catch {
                return nil
            }
            let full = image.string
            let inner = full[(full.firstRange(of: ".xctest/")?.lowerBound ?? full.endIndex)...]
            var folder: File.Path? = image
            for _ in 0..<Swift.max(1, inner.split(separator: "/").count) {
                folder = folder?.parent
            }
            return folder
        #else
            return nil
        #endif
    }
}

extension Package.Resource.Bundle: Swift.Equatable {}
extension Package.Resource.Bundle: Swift.Hashable {}
