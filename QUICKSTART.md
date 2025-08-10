# PackagePilot Quick Start Guide

Get up and running with PackagePilot in minutes! This guide will help you migrate your CocoaPods project to Swift Package Manager quickly and safely.

## ⚡ Quick Start

### 1. Install PackagePilot

```bash
# Clone the repository
git clone https://github.com/kaiserabliz/PackagePilot.git
cd PackagePilot

# Build the tool
swift build -c release

# (Optional) Install globally
cp .build/release/PackagePilot /usr/local/bin/packagepilot
```

### 2. Run Migration

```bash
# Navigate to your project directory
cd /path/to/your/ios/project

# Run the migration tool
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
```

### 3. Follow the Prompts

The tool will:
- ✅ Parse your Podfile and Podfile.lock
- ✅ Check SPM compatibility for each pod
- ✅ Show you the results
- ✅ Ask for confirmation before migrating
- ✅ Generate Package.swift
- ✅ Remove CocoaPods artifacts (optional)

### 4. Open in Xcode

```bash
# Open your project (not workspace!)
open MyApp.xcodeproj
```

## 🎯 Common Use Cases

### Simple App Migration

**Your Podfile**:
```ruby
platform :ios, '14.0'

target 'MyApp' do
  use_frameworks!
  
  pod 'Alamofire', '~> 5.4'
  pod 'SnapKit'
  pod 'Kingfisher', '~> 7.0'
end
```

**Command**:
```bash
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
```

**Result**: All pods migrate successfully! 🎉

### Mixed Compatibility

**Your Podfile**:
```ruby
platform :ios, '14.0'

target 'MyApp' do
  use_frameworks!
  
  pod 'Alamofire', '~> 5.4'        # ✅ SPM supported
  pod 'SnapKit'                    # ✅ SPM supported
  pod 'LegacyLibrary', '~> 1.0'    # ❌ No SPM support
end
```

**Result**: Tool warns you about incompatible pods. You can:
- Keep using CocoaPods for now
- Look for SPM alternatives
- Wait for SPM support

## 🔧 Command Options

```bash
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
```

| Option | Description | Default |
|--------|-------------|---------|
| `-f, --podfile` | Path to Podfile | `./Podfile` |
| `-l, --podfile-lock` | Path to Podfile.lock | `./Podfile.lock` |
| `-p, --project` | Path to Xcode project | Required |

## 📋 What Happens During Migration

### 1. Analysis Phase
```
📋 Parsing Podfile...
Found 3 pods:
  • Alamofire (~> 5.4)
  • SnapKit (latest)
  • Kingfisher (~> 7.0)

🔒 Parsing Podfile.lock...
Resolved versions: ["Alamofire": "5.4.3", "SnapKit": "1.2.0", "Kingfisher": "7.0.1"]
```

### 2. Compatibility Check
```
🔍 Checking SPM compatibility...
✅ Alamofire: SPM supported
   📦 Package URL: https://github.com/Alamofire/Alamofire
   🏷️  Matched tag: 5.4.3
```

### 3. Migration
```
✅ All pods support SPM! Ready to migrate.
Proceed with migration? (y/n)
y
Wrote/updated Package.swift
```

### 4. Cleanup
```
Do you want to remove CocoaPods artifacts (Podfile, Podfile.lock, *.xcworkspace)? (y/n)
y
Removed Podfile, Podfile.lock, and workspaces found in current folder.
```

## 🚨 Troubleshooting Quick Fixes

### "No SPM evidence found"
- Check if the pod has SPM support manually
- Look for SPM alternatives
- Keep using CocoaPods for that pod

### "GitHub API rate limit exceeded"
```bash
# Set GitHub token for higher rate limits
export GITHUB_TOKEN="ghp_your_token_here"
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
```

### "Package.swift not found"
- The tool automatically detects the correct branch
- Check the repository manually if needed

### Build errors after migration
```bash
# In Xcode:
# 1. File → Swift Packages → Reset Package Caches
# 2. File → Swift Packages → Resolve Package Versions
# 3. Clean build folder (Cmd+Shift+K)
# 4. Build again (Cmd+B)
```

## 📱 Post-Migration Steps

### 1. Open Project (Not Workspace!)
```bash
open MyApp.xcodeproj  # ✅ Correct
# open MyApp.xcworkspace  # ❌ Don't do this
```

### 2. Add Package Dependencies
- Go to `File → Swift Packages → Add Package Dependency`
- Add each package URL shown in the migration output

### 3. Build and Test
```bash
# Clean and build
xcodebuild clean build -project MyApp.xcodeproj -scheme MyApp

# Run tests
xcodebuild test -project MyApp.xcodeproj -scheme MyApp
```

### 4. Update CI/CD
```yaml
# Remove CocoaPods steps
# - name: Install CocoaPods
#   run: sudo gem install cocoapods

# Update build command
- name: Build
  run: xcodebuild -project MyApp.xcodeproj -scheme MyApp build
```

## 🎯 Success Indicators

You'll know the migration was successful when:

- ✅ `Package.swift` is created in your project root
- ✅ `Podfile` and `Podfile.lock` are removed (if you chose cleanup)
- ✅ Project opens in Xcode without errors
- ✅ All dependencies are resolved
- ✅ App builds and runs successfully

## 🔄 Rollback Plan

If something goes wrong:

1. **Restore from backup**:
   ```bash
   cp -r MyApp_backup MyApp
   ```

2. **Or restore CocoaPods**:
   ```bash
   # Recreate Podfile
   pod init
   
   # Add your pods back
   # pod 'Alamofire', '~> 5.4'
   # pod 'SnapKit'
   
   # Install
   pod install
   ```

## 📞 Need Help?

- **Quick Issues**: Check [Troubleshooting Guide](TROUBLESHOOTING.md)
- **Examples**: See [Examples Guide](EXAMPLES.md)
- **Sample Projects**: Check [Sample Projects](SAMPLE_PROJECTS.md)
- **GitHub Issues**: [Open an issue](https://github.com/kaiserabliz/PackagePilot/issues)

## 🎉 You're Done!

Congratulations! You've successfully migrated from CocoaPods to Swift Package Manager. Your project is now using the modern dependency management system with:

- ✅ Faster build times
- ✅ Better integration with Xcode
- ✅ Automatic dependency resolution
- ✅ No more workspace files
- ✅ Cleaner project structure

---

**Happy coding!** 🚀
