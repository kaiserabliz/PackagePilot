# Sample Projects for PackagePilot

This document provides sample project structures and migration examples to help you understand how PackagePilot works with different types of iOS projects.

## 📋 Table of Contents

- [Project Types](#project-types)
- [Sample Project Structures](#sample-project-structures)
- [Migration Examples](#migration-examples)
- [Before and After Comparisons](#before-and-after-comparisons)

## 🏗️ Project Types

### 1. Simple Single-Target App
A basic iOS app with a single target and common dependencies.

### 2. Multi-Target App
An app with multiple targets (main app, tests, extensions).

### 3. Complex App with Custom Pods
An app with custom pods from private repositories.

### 4. Legacy App Migration
An older app that needs careful migration planning.

## 📁 Sample Project Structures

### Sample 1: Simple Single-Target App

**Project Name**: `SimpleApp`

**Before Migration Structure**:
```
SimpleApp/
├── SimpleApp.xcodeproj/
├── SimpleApp/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   ├── ViewController.swift
│   ├── Models/
│   │   └── User.swift
│   ├── Views/
│   │   └── UserProfileView.swift
│   └── Services/
│       └── NetworkService.swift
├── Podfile
├── Podfile.lock
└── SimpleApp.xcworkspace
```

**Podfile**:
```ruby
platform :ios, '14.0'

target 'SimpleApp' do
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

DEPENDENCIES:
  - Alamofire (~> 5.4)
  - SnapKit
  - Kingfisher (~> 7.0)
```

**After Migration Structure**:
```
SimpleApp/
├── SimpleApp.xcodeproj/
├── SimpleApp/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   ├── ViewController.swift
│   ├── Models/
│   │   └── User.swift
│   ├── Views/
│   │   └── UserProfileView.swift
│   └── Services/
│       └── NetworkService.swift
└── Package.swift
```

**Generated Package.swift**:
```swift
// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SimpleApp",
    platforms: [.iOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/Alamofire/Alamofire", from: "5.4.3"),
        .package(url: "https://github.com/SnapKit/SnapKit", from: "1.2.0"),
        .package(url: "https://github.com/onevcat/Kingfisher", from: "7.0.1"),
    ],
    targets: [
        .target(
            name: "SimpleApp",
            dependencies: [
                "Alamofire",
                "SnapKit",
                "Kingfisher"
            ]
        )
    ]
)
```

### Sample 2: Multi-Target App

**Project Name**: `ComplexApp`

**Before Migration Structure**:
```
ComplexApp/
├── ComplexApp.xcodeproj/
├── ComplexApp/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   ├── ViewControllers/
│   ├── Models/
│   ├── Views/
│   └── Services/
├── ComplexAppTests/
│   ├── ComplexAppTests.swift
│   └── MockData.swift
├── ComplexAppUITests/
│   └── ComplexAppUITests.swift
├── WidgetExtension/
│   ├── WidgetBundle.swift
│   └── WidgetView.swift
├── Podfile
├── Podfile.lock
└── ComplexApp.xcworkspace
```

**Podfile**:
```ruby
platform :ios, '14.0'

target 'ComplexApp' do
  use_frameworks!
  
  pod 'Alamofire', '~> 5.4'
  pod 'RxSwift', '~> 6.0'
  pod 'RxCocoa', '~> 6.0'
  pod 'SnapKit'
  pod 'Kingfisher', '~> 7.0'
end

target 'ComplexAppTests' do
  inherit! :search_paths
  
  pod 'RxBlocking', '~> 6.0'
  pod 'RxTest', '~> 6.0'
end

target 'ComplexAppUITests' do
  inherit! :search_paths
  
  pod 'RxBlocking', '~> 6.0'
end

target 'WidgetExtension' do
  use_frameworks!
  
  pod 'Kingfisher', '~> 7.0'
end
```

**After Migration Structure**:
```
ComplexApp/
├── ComplexApp.xcodeproj/
├── ComplexApp/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   ├── ViewControllers/
│   ├── Models/
│   ├── Views/
│   └── Services/
├── ComplexAppTests/
│   ├── ComplexAppTests.swift
│   └── MockData.swift
├── ComplexAppUITests/
│   └── ComplexAppUITests.swift
├── WidgetExtension/
│   ├── WidgetBundle.swift
│   └── WidgetView.swift
└── Package.swift
```

**Generated Package.swift**:
```swift
// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ComplexApp",
    platforms: [.iOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/Alamofire/Alamofire", from: "5.4.3"),
        .package(url: "https://github.com/ReactiveX/RxSwift", from: "6.5.0"),
        .package(url: "https://github.com/SnapKit/SnapKit", from: "1.2.0"),
        .package(url: "https://github.com/onevcat/Kingfisher", from: "7.0.1"),
    ],
    targets: [
        .target(
            name: "ComplexApp",
            dependencies: [
                "Alamofire",
                "RxSwift",
                "RxCocoa",
                "SnapKit",
                "Kingfisher"
            ]
        ),
        .target(
            name: "ComplexAppTests",
            dependencies: [
                "ComplexApp",
                "RxBlocking",
                "RxTest"
            ]
        ),
        .target(
            name: "ComplexAppUITests",
            dependencies: [
                "ComplexApp",
                "RxBlocking"
            ]
        ),
        .target(
            name: "WidgetExtension",
            dependencies: [
                "Kingfisher"
            ]
        )
    ]
)
```

### Sample 3: Complex App with Custom Pods

**Project Name**: `EnterpriseApp`

**Before Migration Structure**:
```
EnterpriseApp/
├── EnterpriseApp.xcodeproj/
├── EnterpriseApp/
│   ├── AppDelegate.swift
│   ├── ViewControllers/
│   ├── Models/
│   ├── Views/
│   └── Services/
├── Podfile
├── Podfile.lock
└── EnterpriseApp.xcworkspace
```

**Podfile**:
```ruby
platform :ios, '14.0'

target 'EnterpriseApp' do
  use_frameworks!
  
  # Standard pods
  pod 'Alamofire', '~> 5.4'
  pod 'SnapKit'
  
  # Custom company pods
  pod 'CompanyUI', :git => 'https://github.com/company/CompanyUI.git'
  pod 'CompanyNetworking', :git => 'https://github.com/company/CompanyNetworking.git', :branch => 'develop'
  
  # Third-party pods
  pod 'Kingfisher', '~> 7.0'
end
```

**After Migration Structure**:
```
EnterpriseApp/
├── EnterpriseApp.xcodeproj/
├── EnterpriseApp/
│   ├── AppDelegate.swift
│   ├── ViewControllers/
│   ├── Models/
│   ├── Views/
│   └── Services/
└── Package.swift
```

**Generated Package.swift**:
```swift
// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "EnterpriseApp",
    platforms: [.iOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/Alamofire/Alamofire", from: "5.4.3"),
        .package(url: "https://github.com/SnapKit/SnapKit", from: "1.2.0"),
        .package(url: "https://github.com/company/CompanyUI", branch: "main"),
        .package(url: "https://github.com/company/CompanyNetworking", branch: "develop"),
        .package(url: "https://github.com/onevcat/Kingfisher", from: "7.0.1"),
    ],
    targets: [
        .target(
            name: "EnterpriseApp",
            dependencies: [
                "Alamofire",
                "SnapKit",
                "CompanyUI",
                "CompanyNetworking",
                "Kingfisher"
            ]
        )
    ]
)
```

## 🔄 Migration Examples

### Example 1: Simple Migration

**Command**:
```bash
cd SimpleApp
swift run PackagePilot -f Podfile -l Podfile.lock -p SimpleApp.xcodeproj
```

**Output**:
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
y
Wrote/updated Package.swift
Do you want to remove CocoaPods artifacts (Podfile, Podfile.lock, *.xcworkspace)? (y/n)
y
Removed Podfile, Podfile.lock, and workspaces found in current folder.
Next steps:
1) Open Xcode -> File -> Swift Packages -> Add Package Dependency to add each package URL if Xcode didn't auto-attach them.
2) Replace Pod imports if necessary and run tests.
```

### Example 2: Mixed Compatibility

**Command**:
```bash
cd MixedApp
swift run PackagePilot -f Podfile -l Podfile.lock -p MixedApp.xcodeproj
```

**Output**:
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

## 📊 Before and After Comparisons

### File Structure Comparison

| File Type | Before (CocoaPods) | After (SPM) |
|-----------|-------------------|-------------|
| Dependency Management | `Podfile` + `Podfile.lock` | `Package.swift` |
| Workspace | `.xcworkspace` | `.xcodeproj` |
| Build System | CocoaPods | Swift Package Manager |
| Dependencies | `Pods/` directory | `.build/` directory |

### Build Process Comparison

**Before (CocoaPods)**:
```bash
# Install dependencies
pod install

# Open workspace
open MyApp.xcworkspace

# Build
xcodebuild -workspace MyApp.xcworkspace -scheme MyApp build
```

**After (SPM)**:
```bash
# Dependencies are managed automatically
# Open project
open MyApp.xcodeproj

# Build
xcodebuild -project MyApp.xcodeproj -scheme MyApp build
```

### CI/CD Comparison

**Before (CocoaPods)**:
```yaml
# GitHub Actions example
- name: Install CocoaPods
  run: |
    sudo gem install cocoapods
    pod install

- name: Build
  run: |
    xcodebuild -workspace MyApp.xcworkspace -scheme MyApp build
```

**After (SPM)**:
```yaml
# GitHub Actions example
- name: Build
  run: |
    xcodebuild -project MyApp.xcodeproj -scheme MyApp build
```

## 🎯 Migration Checklist

### Pre-Migration

- [ ] Backup your project
- [ ] Check all pods for SPM compatibility
- [ ] Review breaking changes in newer versions
- [ ] Test current app thoroughly

### During Migration

- [ ] Run PackagePilot tool
- [ ] Review compatibility results
- [ ] Confirm migration when ready
- [ ] Remove CocoaPods artifacts

### Post-Migration

- [ ] Open project in Xcode
- [ ] Add package dependencies if needed
- [ ] Update import statements if necessary
- [ ] Build and test the app
- [ ] Update CI/CD pipelines
- [ ] Update documentation

## 📚 Additional Resources

- [Swift Package Manager Documentation](https://swift.org/package-manager/)
- [CocoaPods Migration Guide](https://guides.cocoapods.org/migrating-to-cocoapods-1-0/)
- [iOS App Architecture](https://developer.apple.com/documentation/swift/package_manager)
- [Xcode Package Manager](https://developer.apple.com/documentation/xcode/adding-package-dependencies-to-your-app)

---

**Need help with your specific project?** Check our [Troubleshooting Guide](TROUBLESHOOTING.md) or [open an issue](https://github.com/kaiserabliz/PackagePilot/issues).
