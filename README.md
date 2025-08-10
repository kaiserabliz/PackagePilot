# PackagePilot

A powerful command-line tool that automates the migration from CocoaPods to Swift Package Manager (SPM) for iOS projects.

## 🚀 Features

- **Smart Pod Detection**: Automatically parses Podfile and Podfile.lock to extract dependencies
- **SPM Compatibility Checking**: Uses GitHub repository analysis to verify SPM support
- **Version Mapping**: Maps CocoaPods versions to GitHub tags for accurate dependency versions
- **Package.swift Generation**: Creates proper SPM dependencies with correct URLs and version constraints
- **CocoaPods Cleanup**: Optionally removes CocoaPods artifacts (Podfile, Podfile.lock, workspace)
- **Interactive Confirmation**: Safe migration with user confirmation prompts
- **Comprehensive Error Handling**: Clear error messages and graceful fallbacks

## 📋 Requirements

- macOS 13.0 or later
- Swift 5.9 or later
- Xcode 14.0 or later (for the migrated project)
- Internet connection (for GitHub API calls)

## 🛠️ Installation

### Option 1: Build from Source
```bash
# Clone the repository
git clone https://github.com/kaiserabliz/PackagePilot.git
cd PackagePilot

# Build the tool
swift build -c release

# Install globally (optional)
cp .build/release/PackagePilot /usr/local/bin/packagepilot
```

### Option 2: Use Swift Package Manager
```bash
# Add as dependency to your project
swift package add https://github.com/kaiserabliz/PackagePilot.git
```

## 📖 Usage

### Basic Usage
```bash
# From your project directory
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
```

### Command Options
- `-f, --podfile`: Path to your Podfile (default: `./Podfile`)
- `-l, --podfile-lock`: Path to your Podfile.lock (default: `./Podfile.lock`)
- `-p, --project`: Path to your Xcode project file (required)

### Example Workflow
```bash
# 1. Navigate to your project directory
cd /path/to/your/ios/project

# 2. Run the migration tool
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj

# 3. Review the compatibility results
# 4. Confirm migration when prompted
# 5. Follow the post-migration steps
```

## 📝 Examples

### Example 1: Simple Migration
```bash
$ swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj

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

### Example 2: Mixed Compatibility
```bash
$ swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj

📊 SPM Compatibility Results:
============================================================
✅ Alamofire: SPM supported
   📦 Package URL: https://github.com/Alamofire/Alamofire
❌ LegacyPod: no SPM evidence found
   🔗 CocoaPods: https://cocoapods.org/pods/LegacyPod

📈 Summary:
  • SPM Compatible: 1
  • SPM Incompatible: 1

⚠️  Some pods don't support SPM. Consider:
   • Waiting for SPM support to be added
   • Looking for SPM alternatives
   • Keeping CocoaPods for now
```

## 🔧 How It Works

### 1. Podfile Parsing
The tool parses your Podfile to extract:
- Pod names
- Version requirements (e.g., `~> 5.4`, `>= 1.0`)

### 2. Podfile.lock Analysis
Extracts resolved versions from Podfile.lock:
- Exact versions used in your project
- Used for accurate SPM version mapping

### 3. SPM Compatibility Checking
For each pod, the tool:
1. **GitHub Repository Detection**: Uses known patterns and special cases
2. **Package.swift Verification**: Checks if the repository has a Package.swift file
3. **Version Tag Matching**: Maps CocoaPods versions to GitHub tags
4. **Fallback Analysis**: Checks CocoaPods.org for SPM support indicators

### 4. Package.swift Generation
Creates a Package.swift with:
- Proper dependency URLs
- Accurate version constraints
- Correct Swift tools version

### 5. CocoaPods Cleanup
Optionally removes:
- Podfile
- Podfile.lock
- .xcworkspace files

## 🎯 Supported Pods

The tool includes special handling for popular pods:

| Pod Name | GitHub Repository | SPM Support |
|----------|------------------|-------------|
| Alamofire | `Alamofire/Alamofire` | ✅ |
| SnapKit | `SnapKit/SnapKit` | ✅ |
| Kingfisher | `onevcat/Kingfisher` | ✅ |
| RxSwift | `ReactiveX/RxSwift` | ✅ |
| SDWebImage | `SDWebImage/SDWebImage` | ✅ |
| AFNetworking | `AFNetworking/AFNetworking` | ✅ |

*The tool also supports generic patterns for other pods.*

## 🔍 Troubleshooting

### Common Issues

#### 1. "No SPM evidence found"
**Cause**: Pod doesn't have a Package.swift file or isn't in the known patterns.
**Solution**: 
- Check if the pod has SPM support manually
- Look for SPM alternatives
- Keep using CocoaPods for that specific pod

#### 2. "GitHub API rate limit exceeded"
**Cause**: Too many API calls to GitHub.
**Solution**: 
- Set a GitHub token: `export GITHUB_TOKEN="your_token_here"`
- Wait and try again later

#### 3. "Package.swift not found"
**Cause**: Repository uses a different default branch.
**Solution**: The tool automatically detects the correct branch.

#### 4. "Version tag not found"
**Cause**: GitHub tag doesn't match the CocoaPods version.
**Solution**: The tool will use the resolved version as a fallback.

### Debug Mode
For detailed debugging, you can add debug output by modifying the source code:
```swift
// In SPMChecker.swift, add more print statements
print("🔍 Debug: Checking repository \(repoURL)")
```

## 📚 Post-Migration Steps

After successful migration:

1. **Open Xcode Project**:
   ```bash
   open MyApp.xcodeproj
   ```

2. **Add Package Dependencies**:
   - Go to `File → Swift Packages → Add Package Dependency`
   - Add each package URL shown in the migration output

3. **Update Import Statements**:
   ```swift
   // Old CocoaPods imports
   import Alamofire
   import SnapKit
   
   // New SPM imports (usually the same)
   import Alamofire
   import SnapKit
   ```

4. **Test Your App**:
   ```bash
   # Clean and build
   xcodebuild clean build -project MyApp.xcodeproj -scheme MyApp
   ```

5. **Run Tests**:
   ```bash
   xcodebuild test -project MyApp.xcodeproj -scheme MyApp
   ```

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

### Development Setup
```bash
# Clone the repository
git clone https://github.com/kaiserabliz/PackagePilot.git
cd PackagePilot

# Build for development
swift build

# Run tests
swift test

# Run the tool
swift run PackagePilot --help
```

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [CocoaPods](https://cocoapods.org/) team for the dependency management system
- [Swift Package Manager](https://swift.org/package-manager/) team for the modern dependency system
- All the open-source library maintainers who support both CocoaPods and SPM

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/kaiserabliz/PackagePilot/issues)
- **Discussions**: [GitHub Discussions](https://github.com/kaiserabliz/PackagePilot/discussions)
- **Documentation**: [Wiki](https://github.com/kaiserabliz/PackagePilot/wiki)

---

**Made with ❤️ for the iOS development community**
