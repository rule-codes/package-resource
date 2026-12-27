import Package_Resource
import Testing

#if os(Linux)
    import Foundation
#endif

extension Package.Resource {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension Package.Resource.Test {
    static let package: Package.Name = "package-resource"
    static let target: Package.Target.Name = "Package Resource Tests"

    static func bundle() throws(Package.Resource.Error) -> Package.Resource.Bundle {
        try unsafe Package.Resource.Bundle(package: package, target: target)
    }

    static func bytes(_ text: Swift.String) -> [Byte] {
        Array(text.utf8).map { Byte($0) }
    }
}

extension Package.Resource.Test.Unit {
    @Test
    func `a copied resource of the test target is read as its bytes`() throws {
        let bundle = try Package.Resource.Test.bundle()
        let bytes = try bundle.bytes(at: "Resources/Sample.swift")
        #expect(bytes == Package.Resource.Test.bytes("enum Sample {}\n"))
    }

    @Test
    func `a resource in a subfolder is read as its bytes`() throws {
        let bundle = try Package.Resource.Test.bundle()
        let bytes = try bundle.bytes(at: "Resources/Nested/Deeper.swift")
        #expect(bytes == Package.Resource.Test.bytes("enum Deeper {}\n"))
    }
}

extension Package.Resource.Test.`Edge Case` {
    @Test
    func `a missing file gives the file error with its path`() throws {
        let bundle = try Package.Resource.Test.bundle()
        #expect {
            _ = try bundle.bytes(at: "Resources/Absent.swift")
        } throws: { error in
            guard case .file(let path) = error as? Package.Resource.Error else { return false }
            return path.string.hasSuffix("Resources/Absent.swift")
        }
    }

    @Test
    func `a folder at the path gives the read error`() throws {
        let bundle = try Package.Resource.Test.bundle()
        #expect {
            _ = try bundle.bytes(at: "Resources/Nested")
        } throws: { error in
            guard case .read = error as? Package.Resource.Error else { return false }
            return true
        }
    }

    @Test
    func `a missing target gives the bundle error with the places looked at`() {
        #expect {
            _ = try unsafe Package.Resource.Bundle(package: Package.Resource.Test.package, target: "Absent Target")
        } throws: { error in
            guard case .bundle(let places) = error as? Package.Resource.Error else { return false }
            return !places.isEmpty && places.allSatisfy { $0.string.contains("package-resource_Absent Target") }
        }
    }

    @Test
    func `a name that no path can hold gives the bundle error with no place looked at`() {
        #expect(throws: Package.Resource.Error.bundle(missing: [])) {
            _ = try unsafe Package.Resource.Bundle(package: "package\0resource", target: Package.Resource.Test.target)
        }
    }

    @Test
    func `an address in no image gives the bundle error with no place looked at`() {
        let nowhere = unsafe UnsafeRawPointer(bitPattern: 1).unsafelyUnwrapped
        #expect(throws: Package.Resource.Error.bundle(missing: [])) {
            _ = try unsafe Package.Resource.Bundle(package: Package.Resource.Test.package, target: Package.Resource.Test.target, image: nowhere)
        }
    }

    #if os(Linux)
        @Test
        func `an image that is no file gives the bundle error with no place looked at`() throws {
            let maps = try Swift.String(contentsOfFile: "/proc/self/maps", encoding: .utf8)
            let line = try #require(maps.split(separator: "\n").first { $0.hasSuffix("[vdso]") })
            let start = try #require(UInt(line.prefix { $0 != "-" }, radix: 16))
            let kernel = unsafe UnsafeRawPointer(bitPattern: start).unsafelyUnwrapped
            #expect(throws: Package.Resource.Error.bundle(missing: [])) {
                _ = try unsafe Package.Resource.Bundle(package: Package.Resource.Test.package, target: Package.Resource.Test.target, image: kernel)
            }
        }

        @Test
        func `a library's bundle is looked for in the library's folder`() throws {
            let library = unsafe unsafeBitCast(Int.self as Any.Type, to: UnsafeRawPointer.self)
            #expect {
                _ = try unsafe Package.Resource.Bundle(package: Package.Resource.Test.package, target: Package.Resource.Test.target, image: library)
            } throws: { error in
                guard case .bundle(let places) = error as? Package.Resource.Error else { return false }
                return places.count == 3 && places.allSatisfy { $0.string.contains("/lib/swift/linux/package-resource_") }
            }
        }
    #endif
}
