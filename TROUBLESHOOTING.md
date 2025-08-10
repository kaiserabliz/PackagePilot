# PackagePilot Troubleshooting Guide

This guide helps you resolve common issues when using PackagePilot to migrate from CocoaPods to Swift Package Manager.

## 📋 Table of Contents

- [Common Issues](#common-issues)
- [Error Messages](#error-messages)
- [Debugging Tips](#debugging-tips)
- [Performance Issues](#performance-issues)
- [Network Issues](#network-issues)
- [Getting Help](#getting-help)

## 🚨 Common Issues

### Issue 1: "No SPM evidence found"

**Symptoms**:
```
❌ LegacyPod: no SPM evidence found
   🔗 CocoaPods: https://cocoapods.org/pods/LegacyPod
```

**Causes**:
- Pod doesn't have a Package.swift file in its repository
- Pod uses a different repository structure
- Pod is not in the known patterns list
- GitHub repository is private or inaccessible

**Solutions**:

1. **Check manually**:
   ```bash
   # Visit the CocoaPods page
   open https://cocoapods.org/pods/LegacyPod
   
   # Check if there's SPM support mentioned
   ```

2. **Look for alternatives**:
   ```bash
   # Search for SPM alternatives
   # Example: Replace LegacyPod with a similar SPM-supported library
   ```

3. **Keep using CocoaPods**:
   ```ruby
   # In your Podfile, keep the problematic pod
   pod 'LegacyPod', '~> 1.0'
   
   # Remove it from SPM migration for now
   ```

### Issue 2: "GitHub API rate limit exceeded"

**Symptoms**:
```
❌ GitHub API rate limit exceeded
```

**Causes**:
- Too many API calls to GitHub
- No GitHub token configured
- Rate limit reset time not reached

**Solutions**:

1. **Set GitHub token**:
   ```bash
   # Create a GitHub personal access token
   # Go to GitHub Settings → Developer settings → Personal access tokens
   
   # Set the token
   export GITHUB_TOKEN="ghp_your_token_here"
   
   # Run migration again
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
   ```

2. **Wait for rate limit reset**:
   ```bash
   # Check rate limit status
   curl -H "Authorization: token $GITHUB_TOKEN" https://api.github.com/rate_limit
   
   # Wait until reset time
   ```

3. **Use cached results**:
   ```bash
   # The tool caches successful results
   # Run again after some time
   ```

### Issue 3: "Package.swift not found"

**Symptoms**:
```
❌ Package.swift not found in repository
```

**Causes**:
- Repository uses a different default branch
- Package.swift is in a subdirectory
- Repository structure is non-standard

**Solutions**:

1. **Check repository manually**:
   ```bash
   # Visit the GitHub repository
   open https://github.com/owner/repo
   
   # Look for Package.swift in different branches
   ```

2. **Verify branch structure**:
   ```bash
   # The tool automatically detects default branches
   # If it fails, check if the repository has a different structure
   ```

### Issue 4: "Version tag not found"

**Symptoms**:
```
🔍 Matched tag: none
```

**Causes**:
- GitHub tag doesn't match CocoaPods version
- Tag format is different
- Version naming convention differs

**Solutions**:

1. **Check tag format**:
   ```bash
   # Visit GitHub repository tags
   open https://github.com/owner/repo/tags
   
   # Look for the correct tag format
   ```

2. **Use resolved version**:
   ```swift
   // The tool will use the resolved version as fallback
   .package(url: "https://github.com/owner/repo", from: "1.2.3")
   ```

## 🔍 Error Messages

### Build Errors

#### "No such module 'PodName'"
```swift
import PodName // Error: No such module 'PodName'
```

**Solution**:
1. **Check Package.swift**:
   ```swift
   // Ensure the dependency is listed
   .package(url: "https://github.com/owner/PodName", from: "1.0.0")
   ```

2. **Add to target dependencies**:
   ```swift
   .target(
       name: "MyApp",
       dependencies: ["PodName"]
   )
   ```

3. **Refresh packages in Xcode**:
   - File → Swift Packages → Reset Package Caches
   - File → Swift Packages → Resolve Package Versions

#### "Package 'PodName' is not compatible with platform"
```swift
// Error: Package 'PodName' is not compatible with platform iOS
```

**Solution**:
1. **Check platform requirements**:
   ```swift
   // In Package.swift, ensure correct platform
   platforms: [.iOS(.v14)]
   ```

2. **Update minimum deployment target**:
   ```swift
   // In your Xcode project settings
   // Set minimum deployment target to match
   ```

### Network Errors

#### "Network request failed"
```
❌ Network request failed: timeout
```

**Solution**:
1. **Check internet connection**
2. **Use VPN if needed**
3. **Retry the command**

#### "SSL certificate error"
```
❌ SSL certificate error
```

**Solution**:
1. **Update certificates**:
   ```bash
   # Update system certificates
   sudo security find-certificate -a -p /System/Library/Keychains/SystemRootCertificates.keychain > /tmp/certs.pem
   ```

2. **Check system date**:
   ```bash
   # Ensure system date is correct
   date
   ```

## 🐛 Debugging Tips

### Enable Verbose Output

Add debug prints to the source code:

```swift
// In SPMChecker.swift
print("🔍 Debug: Checking repository \(repoURL)")
print("🔍 Debug: Resolved version: \(resolved ?? "nil")")
```

### Check Network Requests

```bash
# Monitor network requests
sudo tcpdump -i any -n host api.github.com

# Or use network debugging tools
```

### Verify File Parsing

```bash
# Check if Podfile is parsed correctly
cat Podfile

# Check if Podfile.lock is parsed correctly
cat Podfile.lock
```

### Test Individual Components

```bash
# Test Podfile parsing
swift test --filter PodfileParserTests

# Test Podfile.lock parsing
swift test --filter PodfileLockParserTests
```

## ⚡ Performance Issues

### Slow Migration

**Symptoms**: Migration takes a long time

**Causes**:
- Many pods to check
- Slow network connection
- GitHub API rate limiting

**Solutions**:

1. **Use GitHub token**:
   ```bash
   export GITHUB_TOKEN="your_token"
   ```

2. **Run during off-peak hours**

3. **Check fewer pods at once**:
   ```ruby
   # Temporarily comment out some pods
   # pod 'SlowPod', '~> 1.0'
   ```

### Memory Issues

**Symptoms**: Tool crashes or uses too much memory

**Solutions**:

1. **Close other applications**

2. **Increase system memory** (if possible)

3. **Process pods in batches** (future enhancement)

## 🌐 Network Issues

### GitHub API Unavailable

**Symptoms**:
```
❌ GitHub API unavailable
```

**Solutions**:

1. **Check GitHub status**:
   ```bash
   # Visit GitHub status page
   open https://www.githubstatus.com/
   ```

2. **Use cached results**:
   ```bash
   # The tool caches successful API calls
   # Wait and try again
   ```

3. **Use alternative methods**:
   ```bash
   # The tool falls back to CocoaPods.org scraping
   ```

### CocoaPods.org Unavailable

**Symptoms**:
```
❌ CocoaPods.org unavailable
```

**Solutions**:

1. **Check CocoaPods status**:
   ```bash
   # Visit CocoaPods status
   open https://status.cocoapods.org/
   ```

2. **Use GitHub-only mode** (future enhancement)

3. **Manual verification**:
   ```bash
   # Check repositories manually
   open https://github.com/owner/repo
   ```

## 🆘 Getting Help

### Before Asking for Help

1. **Check this troubleshooting guide**

2. **Search existing issues**:
   ```bash
   # Search GitHub issues
open https://github.com/kaiserabliz/PackagePilot/issues
   ```

3. **Collect debug information**:
   ```bash
   # Run with debug output
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj 2>&1 | tee debug.log
   ```

### Creating a Good Issue Report

When creating an issue, include:

1. **Environment**:
   ```bash
   # macOS version
   sw_vers
   
   # Swift version
   swift --version
   
   # Xcode version
   xcodebuild -version
   ```

2. **Podfile content**:
   ```ruby
   # Include your Podfile
   cat Podfile
   ```

3. **Error output**:
   ```bash
   # Include full error output
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj
   ```

4. **Steps to reproduce**:
   ```bash
   # List exact steps
   1. Create new project
   2. Add Podfile with specific pods
   3. Run pod install
   4. Run PackagePilot
   5. See error
   ```

### Alternative Support Channels

1. **GitHub Discussions**:
   ```bash
   open https://github.com/kaiserabliz/PackagePilot/discussions
   ```

2. **Stack Overflow**:
   - Tag: `packagepilot`
   - Tag: `swift-package-manager`
   - Tag: `cocoapods`

3. **Community Forums**:
   - iOS Dev Weekly
   - Swift Forums

## 🔧 Advanced Troubleshooting

### Custom Repository Issues

If you have custom pods:

```ruby
# Podfile with custom repository
pod 'CustomPod', :git => 'https://github.com/company/CustomPod.git'
```

**Solutions**:

1. **Check repository structure**:
   ```bash
   # Clone and check
   git clone https://github.com/company/CustomPod.git
   ls -la CustomPod/
   ```

2. **Add Package.swift** (if you own the repository):
   ```swift
   // swift-tools-version:5.9
   import PackageDescription
   
   let package = Package(
       name: "CustomPod",
       platforms: [.iOS(.v14)],
       products: [
           .library(name: "CustomPod", targets: ["CustomPod"])
       ],
       targets: [
           .target(name: "CustomPod")
       ]
   )
   ```

### Private Repository Issues

For private repositories:

1. **Set up authentication**:
   ```bash
   # Use GitHub token with private repo access
   export GITHUB_TOKEN="ghp_token_with_private_access"
   ```

2. **Check repository permissions**:
   ```bash
   # Verify token has access
   curl -H "Authorization: token $GITHUB_TOKEN" https://api.github.com/repos/owner/private-repo
   ```

### Version Conflict Resolution

If you encounter version conflicts:

1. **Check dependency tree**:
   ```bash
   # Use CocoaPods to see dependency tree
   pod dependency
   ```

2. **Resolve conflicts manually**:
   ```swift
   // In Package.swift, specify exact versions
   .package(url: "https://github.com/owner/repo", .exact("1.2.3"))
   ```

3. **Use version ranges**:
   ```swift
   // Use version ranges for flexibility
   .package(url: "https://github.com/owner/repo", "1.2.0"..<"2.0.0")
   ```

---

**Still having issues?** [Open an issue](https://github.com/kaiserabliz/PackagePilot/issues) with detailed information about your problem.
