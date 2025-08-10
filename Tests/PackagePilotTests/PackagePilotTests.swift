import XCTest
@testable import PackagePilot

final class PackagePilotTests: XCTestCase {
    
    func testPodfileParsing() throws {
        let podfileContent = """
        platform :ios, '14.0'
        
        target 'MyApp' do
          use_frameworks!
          pod 'Alamofire', '~> 5.4'
          pod 'SnapKit'
        end
        """
        
        let pods = PodfileParser.parseContent(podfileContent)
        
        XCTAssertEqual(pods.count, 2)
        XCTAssertEqual(pods[0].name, "Alamofire")
        XCTAssertEqual(pods[0].versionRequirement, "~> 5.4")
        XCTAssertEqual(pods[1].name, "SnapKit")
        XCTAssertNil(pods[1].versionRequirement)
    }
    
    func testPodfileLockParsing() throws {
        let podfileLockContent = """
        PODS:
          - Alamofire (5.4.3)
          - SnapKit (1.2.0)
        
        DEPENDENCIES:
          - Alamofire (~> 5.4)
          - SnapKit
        """
        
        let resolvedVersions = PodfileLockParser.parseContent(podfileLockContent)
        
        XCTAssertEqual(resolvedVersions["Alamofire"], "5.4.3")
        XCTAssertEqual(resolvedVersions["SnapKit"], "1.2.0")
    }
}
