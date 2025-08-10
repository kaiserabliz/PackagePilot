import ArgumentParser
import Foundation

struct Migrate: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Check compatibility and migrate project"
    )
    
    @Option(name: .customShort("f"), help: "Path to the Podfile.")
    var podfile: String
    
    @Option(name: .customShort("l"), help: "Path to the Podfile.lock.")
    var podfileLock: String
    
    @Option(name: .customShort("p"), help: "Path to the Xcode project.")
    var project: String
    
    func run() throws {
        print("🚀 PackagePilot - CocoaPods to Swift Package Manager Migration Tool")
        print(String(repeating: "=", count: 60))
        
        // Parse Podfile
        print("\n📋 Parsing Podfile...")
        let pods = try PodfileParser.parse(from: podfile)
        print("Found \(pods.count) pods:")
        for pod in pods {
            let version = pod.versionRequirement ?? "latest"
            print("  • \(pod.name) (\(version))")
        }
        
        // Parse Podfile.lock for resolved versions
        print("\n🔒 Parsing Podfile.lock...")
        let resolvedVersions = try PodfileLockParser.parse(from: podfileLock)
        print("Resolved versions: \(resolvedVersions)")
        
        print("\n🔍 Checking SPM compatibility...")
        let results = pods.map { pod in
            SPMChecker.checkPod(pod, resolved: resolvedVersions[pod.name])
        }
        
        // Display results
        print("\n📊 SPM Compatibility Results:")
        print(String(repeating: "=", count: 60))
        
        var spmCompatible = 0
        var spmIncompatible = 0
        var compatiblePods: [PodCheckResult] = []
        var incompatiblePods: [PodCheckResult] = []
        
        for result in results {
            let status = result.isSPMSupported ? "✅" : "❌"
            let reason = result.failureReason ?? "SPM supported"
            print("\(status) \(result.pod.name): \(reason)")
            
            if result.isSPMSupported {
                spmCompatible += 1
                compatiblePods.append(result)
                if let url = result.packageURL {
                    print("   📦 Package URL: \(url)")
                }
                if let tag = result.matchedTag {
                    print("   🏷️  Matched tag: \(tag)")
                }
            } else {
                spmIncompatible += 1
                incompatiblePods.append(result)
                if let url = result.cocoaPodsURL {
                    print("   🔗 CocoaPods: \(url)")
                }
            }
        }
        
        // Enhanced Summary
        print("\n📈 Summary:")
        print("  • SPM Compatible: \(spmCompatible)")
        print("  • SPM Incompatible: \(spmIncompatible)")
        
        // Detailed Compatible Pods List
        if !compatiblePods.isEmpty {
            print("\n✅ SPM Compatible Pods (\(compatiblePods.count)):")
            print(String(repeating: "-", count: 40))
            for (index, pod) in compatiblePods.enumerated() {
                print("\(index + 1). \(pod.pod.name)")
                if let url = pod.packageURL {
                    print("   📦 GitHub: \(url)")
                }
                if let tag = pod.matchedTag {
                    print("   🏷️  Tag: \(tag)")
                } else if let version = pod.resolvedVersion {
                    print("   📋 Version: \(version)")
                }
                if let requirement = pod.pod.versionRequirement {
                    print("   📝 Requirement: \(requirement)")
                }
                print()
            }
        }
        
        // Detailed Incompatible Pods List
        if !incompatiblePods.isEmpty {
            print("\n❌ SPM Incompatible Pods (\(incompatiblePods.count)):")
            print(String(repeating: "-", count: 40))
            for (index, pod) in incompatiblePods.enumerated() {
                print("\(index + 1). \(pod.pod.name)")
                if let url = pod.cocoaPodsURL {
                    print("   🔗 CocoaPods: \(url)")
                }
                if let reason = pod.failureReason {
                    print("   ❓ Reason: \(reason)")
                }
                if let requirement = pod.pod.versionRequirement {
                    print("   📝 Requirement: \(requirement)")
                }
                print()
            }
        }
        
        if spmIncompatible > 0 {
            print("\n⚠️  Some pods don't support SPM. Consider:")
            print("   • Waiting for SPM support to be added")
            print("   • Looking for SPM alternatives")
            print("   • Keeping CocoaPods for now")
            print("\n💡 Tips:")
            print("   • Check GitHub repositories manually for SPM support")
            print("   • Look for SPM alternatives on Swift Package Index")
            print("   • Consider forking and adding SPM support yourself")
            return
        }
        
        print("\n✅ All pods support SPM! Ready to migrate.")
        print("Proceed with migration? (y/n)")
        
        if let answer = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
           answer == "y" || answer == "yes" {
            try Migrator.migrate(projectPath: project, results: results)
        } else {
            print("Migration cancelled.")
        }
    }
}
