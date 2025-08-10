# PackagePilot Examples

This document provides comprehensive examples of using PackagePilot in various real-world scenarios.

## 📋 Table of Contents

- [Basic Examples](#basic-examples)
- [Advanced Scenarios](#advanced-scenarios)
- [Troubleshooting Examples](#troubleshooting-examples)
- [Sample Projects](#sample-projects)

## 🚀 Basic Examples

### Example 1: Simple iOS App Migration

**Scenario**: Migrating a basic iOS app with common networking and UI libraries.

**Podfile**:
```ruby
platform :ios, '14.0'

target 'MyApp' do
  use_frameworks!
  
  pod 'Alamofire', '~> 5.4'
  pod 'SnapKit'
  pod 'Kingfisher', '~> 7.0'
end
```

**Podfile.lock** (relevant section):
```
PODS:
  - Alamofire (5.4.3)
  - SnapKit (1.2.0)
  - Kingfisher (7.0.1)
```

**Command**:
```bash
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
```

**Expected Output**:
```
🚀 PackagePilot - CocoaPods to Swift Package Manager Migration Tool
============================================================

📋 Parsing Podfile...
Found 3 pods:
  • Alamofire (~> 5.4)
  • SnapKit (latest)
  • Kingfisher (~> 7.0)

🔒 Parsing Podfile.lock...
Resolved versions: ["Alamofire": "5.4.3", "SnapKit": "1.2.0", "Kingfisher": "7.0.1"]

🔍 Checking SPM compatibility...
✅ All pods support SPM!

📊 SPM Compatibility Results:
============================================================
✅ Alamofire: SPM supported
   📦 Package URL: https://github.com/Alamofire/Alamofire
   🏷️  Matched tag: 5.4.3
✅ SnapKit: SPM supported
   📦 Package URL: https://github.com/SnapKit/SnapKit
✅ Kingfisher: SPM supported
   📦 Package URL: https://github.com/onevcat/Kingfisher

📈 Summary:
  • SPM Compatible: 3
  • SPM Incompatible: 0

✅ All pods support SPM! Ready to migrate.
Proceed with migration? (y/n)
```

### Example 2: Complex App with Multiple Targets

**Scenario**: Migrating an app with multiple targets and different dependency requirements.

**Podfile**:
```ruby
platform :ios, '14.0'

target 'MyApp' do
  use_frameworks!
  
  pod 'Alamofire', '~> 5.4'
  pod 'SnapKit'
  pod 'RxSwift', '~> 6.0'
  pod 'RxCocoa', '~> 6.0'
end

target 'MyAppTests' do
  inherit! :search_paths
  
  pod 'RxBlocking', '~> 6.0'
  pod 'RxTest', '~> 6.0'
end

target 'MyAppUITests' do
  inherit! :search_paths
  
  pod 'RxBlocking', '~> 6.0'
end
```

**Command**:
```bash
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
```

**Note**: The tool will process all dependencies across all targets and create a unified Package.swift.

## 🔧 Advanced Scenarios

### Example 3: Mixed SPM Compatibility

**Scenario**: Some pods support SPM, others don't.

**Podfile**:
```ruby
platform :ios, '14.0'

target 'MyApp' do
  use_frameworks!
  
  pod 'Alamofire', '~> 5.4'        # ✅ SPM supported
  pod 'SnapKit'                    # ✅ SPM supported
  pod 'LegacyLibrary', '~> 1.0'    # ❌ No SPM support
  pod 'CustomPod'                   # ❌ No SPM support
end
```

**Expected Output**:
```
📊 SPM Compatibility Results:
============================================================
✅ Alamofire: SPM supported
   📦 Package URL: https://github.com/Alamofire/Alamofire
   🏷️  Matched tag: 5.4.3
✅ SnapKit: SPM supported
   📦 Package URL: https://github.com/SnapKit/SnapKit
❌ LegacyLibrary: no SPM evidence found
   🔗 CocoaPods: https://cocoapods.org/pods/LegacyLibrary
❌ CustomPod: no SPM evidence found
   🔗 CocoaPods: https://cocoapods.org/pods/CustomPod

📈 Summary:
  • SPM Compatible: 2
  • SPM Incompatible: 2

⚠️  Some pods don't support SPM. Consider:
   • Waiting for SPM support to be added
   • Looking for SPM alternatives
   • Keeping CocoaPods for now
```

**Recommendation**: Keep using CocoaPods until all dependencies support SPM.

### Example 4: Version Conflicts

**Scenario**: Pods with specific version requirements that need careful mapping.

**Podfile**:
```ruby
platform :ios, '14.0'

target 'MyApp' do
  use_frameworks!
  
  pod 'Alamofire', '~> 5.4'
  pod 'RxSwift', '~> 6.0'
  pod 'RxCocoa', '~> 6.0'
  pod 'SDWebImage', '~> 5.0'
end
```

**Podfile.lock**:
```
PODS:
  - Alamofire (5.4.3)
  - RxSwift (6.5.0)
  - RxCocoa (6.5.0)
  - SDWebImage (5.18.8)
```

**Generated Package.swift**:
```swift
// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MyApp",
    platforms: [.iOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/Alamofire/Alamofire", from: "5.4.3"),
        .package(url: "https://github.com/ReactiveX/RxSwift", from: "6.5.0"),
        .package(url: "https://github.com/SDWebImage/SDWebImage", from: "5.18.8"),
    ],
    targets: [
        .target(
            name: "MyApp",
            dependencies: [
                "Alamofire",
                "RxSwift",
                "RxCocoa",
                "SDWebImage"
            ]
        )
    ]
)
```

## 🔍 Troubleshooting Examples

### Example 5: GitHub API Rate Limiting

**Scenario**: Hitting GitHub API rate limits during migration.

**Error**:
```
❌ GitHub API rate limit exceeded
```

**Solution**:
```bash
# Set GitHub token for higher rate limits
export GITHUB_TOKEN="ghp_your_token_here"

# Run migration again
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
```

### Example 6: Custom Pod Repository

**Scenario**: Pod from a private or custom repository.

**Podfile**:
```ruby
platform :ios, '14.0'

target 'MyApp' do
  use_frameworks!
  
  pod 'Alamofire', '~> 5.4'
  pod 'CustomPod', :git => 'https://github.com/company/CustomPod.git'
end
```

**Note**: The tool will attempt to check the custom repository for SPM support.

### Example 7: Pod with Different Branch

**Scenario**: Pod that uses a different default branch.

**Podfile**:
```ruby
platform :ios, '14.0'

target 'MyApp' do
  use_frameworks!
  
  pod 'Alamofire', '~> 5.4'
  pod 'LegacyPod', :git => 'https://github.com/company/LegacyPod.git', :branch => 'develop'
end
```

**Note**: The tool automatically detects the correct branch for Package.swift verification.

## 📱 Sample Projects

### Sample 1: Networking App

**Project Structure**:
```
NetworkingApp/
├── NetworkingApp.xcodeproj
├── Podfile
├── Podfile.lock
└── NetworkingApp/
    ├── AppDelegate.swift
    ├── ViewController.swift
    └── NetworkManager.swift
```

**Podfile**:
```ruby
platform :ios, '14.0'

target 'NetworkingApp' do
  use_frameworks!
  
  pod 'Alamofire', '~> 5.4'
  pod 'SwiftyJSON', '~> 5.0'
  pod 'ReachabilitySwift', '~> 5.0'
end
```

**Migration Command**:
```bash
cd NetworkingApp
swift run PackagePilot -f Podfile -l Podfile.lock -p NetworkingApp.xcodeproj
```

### Sample 2: UI-Heavy App

**Project Structure**:
```
UIApp/
├── UIApp.xcodeproj
├── Podfile
├── Podfile.lock
└── UIApp/
    ├── AppDelegate.swift
    ├── MainViewController.swift
    ├── CustomViews/
    └── Extensions/
```

**Podfile**:
```ruby
platform :ios, '14.0'

target 'UIApp' do
  use_frameworks!
  
  pod 'SnapKit'
  pod 'Kingfisher', '~> 7.0'
  pod 'Lottie', '~> 4.0'
  pod 'Hero', '~> 1.6'
end
```

**Migration Command**:
```bash
cd UIApp
swift run PackagePilot -f Podfile -l Podfile.lock -p UIApp.xcodeproj
```

### Sample 3: Reactive App

**Project Structure**:
```
ReactiveApp/
├── ReactiveApp.xcodeproj
├── Podfile
├── Podfile.lock
└── ReactiveApp/
    ├── AppDelegate.swift
    ├── ViewModels/
    ├── Views/
    └── Services/
```

**Podfile**:
```ruby
platform :ios, '14.0'

target 'ReactiveApp' do
  use_frameworks!
  
  pod 'RxSwift', '~> 6.0'
  pod 'RxCocoa', '~> 6.0'
  pod 'RxDataSources', '~> 5.0'
  pod 'Alamofire', '~> 5.4'
end

target 'ReactiveAppTests' do
  inherit! :search_paths
  
  pod 'RxBlocking', '~> 6.0'
  pod 'RxTest', '~> 6.0'
end
```

**Migration Command**:
```bash
cd ReactiveApp
swift run PackagePilot -f Podfile -l Podfile.lock -p ReactiveApp.xcodeproj
```

## 🎯 Best Practices

### Before Migration

1. **Backup Your Project**:
   ```bash
   cp -r MyApp MyApp_backup
   ```

2. **Check Pod Compatibility**:
   ```bash
   # Run a dry test first
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
   ```

3. **Review Dependencies**:
   - Check if all pods support SPM
   - Look for SPM alternatives if needed
   - Consider breaking changes

### During Migration

1. **Review the Output**:
   - Check all compatibility results
   - Verify package URLs
   - Confirm version mappings

2. **Test the Migration**:
   - Build the project after migration
   - Run tests
   - Check for import issues

### After Migration

1. **Update Import Statements** (if needed):
   ```swift
   // Some pods might have different import names
   import RxSwift
   import RxCocoa
   ```

2. **Test Thoroughly**:
   ```bash
   xcodebuild clean build -project MyApp.xcodeproj -scheme MyApp
   xcodebuild test -project MyApp.xcodeproj -scheme MyApp
   ```

3. **Update CI/CD**:
   - Remove CocoaPods installation steps
   - Update build scripts
   - Update documentation

## 📚 Additional Resources

- [Swift Package Manager Documentation](https://swift.org/package-manager/)
- [CocoaPods Migration Guide](https://guides.cocoapods.org/migrating-to-cocoapods-1-0/)
- [GitHub API Documentation](https://docs.github.com/en/rest)
- [iOS App Architecture](https://developer.apple.com/documentation/swift/package_manager)

---

**Need help?** Check our [Troubleshooting Guide](TROUBLESHOOTING.md) or [open an issue](https://github.com/kaiserabliz/PackagePilot/issues).
