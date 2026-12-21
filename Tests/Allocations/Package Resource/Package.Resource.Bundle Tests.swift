#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Package_Resource
    import Testing

    extension Allocations {
        static let resourcePackage: Package.Name = "package-resource-allocations"
        static let resourceTarget: Package.Target.Name = "Package Resource Allocations"

        static func resourceBundle() throws -> Package.Resource.Bundle {
            do throws(Package.Resource.Error) {
                return try unsafe Package.Resource.Bundle(package: resourcePackage, target: resourceTarget)
            } catch {
                guard case .bundle(let places) = error, let place = places.last else { throw error }
                try File.System.Create.Directory.create(at: place, intermediates: .created)
                let bytes: [Byte] = Array("sample\n".utf8).map { Byte($0) }
                try File.System.Write.Atomic.write(bytes.span, to: place.appending("Sample"))
                return try unsafe Package.Resource.Bundle(package: resourcePackage, target: resourceTarget)
            }
        }

        @Test
        func `Package.Resource.Bundle.init(package:target:image:) finds the target's bundle`() throws {
            _ = try Self.resourceBundle()
            Self.record("Package.Resource.Bundle.init(package:target:image:)", expected: 23) {
                do throws(Package.Resource.Error) {
                    Benchmark.consume(
                        try unsafe Package.Resource.Bundle(package: Self.resourcePackage, target: Self.resourceTarget)
                    )
                } catch {}
            }
        }

        @Test
        func `Package.Resource.Bundle.bytes(at:) reads a file of the bundle`() throws {
            let bundle = try Self.resourceBundle()
            let path: File.Path = "Sample"
            Self.record("Package.Resource.Bundle.bytes(at:)", expected: 4) {
                do throws(Package.Resource.Error) {
                    Benchmark.consume(try bundle.bytes(at: path))
                } catch {}
            }
        }
    }
#endif
