import Package_Resource
import Testing

extension Package.Resource {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension Package.Resource.Test.Unit {
    @Test
    func `the namespace nests in Package`() {
        #expect(Package.Resource.self == Package.Resource.self)
    }
}
