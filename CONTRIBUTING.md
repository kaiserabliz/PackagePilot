# Contributing to PackagePilot

Thank you for your interest in contributing to PackagePilot! This guide will help you get started with contributing to the project.

## 📋 Table of Contents

- [Getting Started](#getting-started)
- [Development Setup](#development-setup)
- [Code Style](#code-style)
- [Testing](#testing)
- [Submitting Changes](#submitting-changes)
- [Issue Guidelines](#issue-guidelines)
- [Feature Requests](#feature-requests)
- [Documentation](#documentation)

## 🚀 Getting Started

### Prerequisites

- macOS 13.0 or later
- Swift 5.9 or later
- Xcode 14.0 or later
- Git

### Fork and Clone

1. **Fork the repository**:
   ```bash
   # Go to the repository on GitHub
open https://github.com/kaiserabliz/PackagePilot
   
   # Click "Fork" button
   ```

2. **Clone your fork**:
   ```bash
   git clone https://github.com/kaiserabliz/PackagePilot.git
cd PackagePilot
   ```

3. **Add upstream remote**:
   ```bash
   git remote add upstream https://github.com/kaiserabliz/PackagePilot.git
   ```

## 🛠️ Development Setup

### Build the Project

```bash
# Build for development
swift build

# Build for release
swift build -c release

# Run the tool
swift run PackagePilot --help
```

### Run Tests

```bash
# Run all tests
swift test

# Run specific test
swift test --filter PodfileParserTests

# Run tests with verbose output
swift test --verbose
```

### Development Workflow

1. **Create a feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes**

3. **Run tests**:
   ```bash
   swift test
   ```

4. **Build and test the tool**:
   ```bash
   swift build
   swift run PackagePilot -f SamplePodfile -l SamplePodfile.lock -p MyApp.xcodeproj
   ```

5. **Commit your changes**:
   ```bash
   git add .
   git commit -m "feat: add new feature description"
   ```

6. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```

7. **Create a pull request**

## 📝 Code Style

### Swift Style Guidelines

We follow the [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/) and use SwiftLint for consistency.

#### Naming Conventions

```swift
// ✅ Good
struct PodDependency {
    let name: String
    let versionRequirement: String?
}

func parsePodfile(from path: String) throws -> [PodDependency] {
    // Implementation
}

// ❌ Bad
struct podDependency {
    let Name: String
    let version_requirement: String?
}

func ParsePodfile(from path: String) throws -> [podDependency] {
    // Implementation
}
```

#### Error Handling

```swift
// ✅ Good
enum PodfileParserError: Error {
    case fileNotFound(String)
    case invalidFormat(String)
    case unsupportedVersion(String)
}

func parsePodfile(from path: String) throws -> [PodDependency] {
    guard FileManager.default.fileExists(atPath: path) else {
        throw PodfileParserError.fileNotFound(path)
    }
    // Implementation
}

// ❌ Bad
func parsePodfile(from path: String) -> [PodDependency]? {
    // Returns nil on error
}
```

#### Documentation

```swift
/// Parses a Podfile and extracts pod dependencies.
///
/// - Parameter path: The path to the Podfile
/// - Returns: An array of pod dependencies
/// - Throws: `PodfileParserError` if the file cannot be parsed
func parsePodfile(from path: String) throws -> [PodDependency] {
    // Implementation
}
```

### Project Structure

```
PackagePilot/
├── Package.swift                 # Package definition
├── Sources/
│   └── PackagePilot/
│       ├── main.swift           # Entry point
│       ├── Commands.swift       # CLI commands
│       ├── PodfileParser.swift  # Podfile parsing
│       ├── PodfileLockParser.swift # Podfile.lock parsing
│       ├── SPMChecker.swift     # SPM compatibility checking
│       ├── GitHubHelper.swift   # GitHub API integration
│       ├── CocoaPodsAPI.swift   # CocoaPods API integration
│       └── Migrator.swift       # Migration logic
├── Tests/
│   └── PackagePilotTests/
│       └── PackagePilotTests.swift   # Unit tests
├── README.md                    # Main documentation
├── EXAMPLES.md                  # Usage examples
├── TROUBLESHOOTING.md           # Troubleshooting guide
└── CONTRIBUTING.md              # This file
```

## 🧪 Testing

### Writing Tests

We use XCTest for unit testing. All new features should include tests.

#### Test Structure

```swift
import XCTest
@testable import PackagePilot

final class PodfileParserTests: XCTestCase {
    
    func testParseBasicPodfile() throws {
        // Given
        let podfileContent = """
        platform :ios, '14.0'
        
        target 'MyApp' do
          use_frameworks!
          pod 'Alamofire', '~> 5.4'
          pod 'SnapKit'
        end
        """
        
        // When
        let pods = try PodfileParser.parse(from: podfileContent)
        
        // Then
        XCTAssertEqual(pods.count, 2)
        XCTAssertEqual(pods[0].name, "Alamofire")
        XCTAssertEqual(pods[0].versionRequirement, "~> 5.4")
        XCTAssertEqual(pods[1].name, "SnapKit")
        XCTAssertNil(pods[1].versionRequirement)
    }
    
    func testParseInvalidPodfile() {
        // Given
        let invalidContent = "invalid content"
        
        // When & Then
        XCTAssertThrowsError(try PodfileParser.parse(from: invalidContent)) { error in
            XCTAssertTrue(error is PodfileParserError)
        }
    }
}
```

#### Test Naming

- Test methods should be descriptive: `testParseBasicPodfile()`
- Use `test` prefix for all test methods
- Group related tests in the same test class

#### Test Data

Create test data files in the test bundle:

```swift
// In test method
let testData = try loadTestData(named: "SamplePodfile")

// Helper method
private func loadTestData(named name: String) throws -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil),
          let data = try? Data(contentsOf: url),
          let string = String(data: data, encoding: .utf8) else {
        throw TestError.testDataNotFound(name)
    }
    return string
}
```

### Running Tests

```bash
# Run all tests
swift test

# Run specific test class
swift test --filter PodfileParserTests

# Run specific test method
swift test --filter PodfileParserTests/testParseBasicPodfile

# Run tests with coverage
swift test --enable-code-coverage
```

### Integration Tests

For integration tests that require network calls:

```swift
final class SPMCheckerIntegrationTests: XCTestCase {
    
    func testCheckAlamofireSPMCompatibility() async throws {
        // Given
        let pod = PodDependency(name: "Alamofire", versionRequirement: "~> 5.4")
        
        // When
        let result = SPMChecker.checkPod(pod, resolved: "5.4.3")
        
        // Then
        XCTAssertTrue(result.isSPMSupported)
        XCTAssertNotNil(result.packageURL)
        XCTAssertEqual(result.packageURL?.absoluteString, "https://github.com/Alamofire/Alamofire")
    }
}
```

## 📤 Submitting Changes

### Pull Request Process

1. **Create a feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes**:
   - Write code
   - Add tests
   - Update documentation

3. **Run tests and build**:
   ```bash
   swift test
   swift build
   ```

4. **Commit your changes**:
   ```bash
   git add .
   git commit -m "feat: add new feature description"
   ```

5. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```

6. **Create a pull request**:
   - Go to your fork on GitHub
   - Click "New Pull Request"
   - Fill out the PR template

### Commit Message Format

We use [Conventional Commits](https://www.conventionalcommits.org/) format:

```
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]
```

**Types**:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

**Examples**:
```bash
git commit -m "feat: add support for custom pod repositories"
git commit -m "fix: resolve GitHub API rate limiting issue"
git commit -m "docs: update troubleshooting guide"
git commit -m "test: add integration tests for SPM checker"
```

### Pull Request Template

When creating a PR, use this template:

```markdown
## Description
Brief description of the changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Test addition/update
- [ ] Other (please describe)

## Testing
- [ ] Unit tests pass
- [ ] Integration tests pass
- [ ] Manual testing completed

## Checklist
- [ ] Code follows style guidelines
- [ ] Documentation updated
- [ ] Tests added/updated
- [ ] No breaking changes

## Related Issues
Closes #123
```

## 🐛 Issue Guidelines

### Reporting Bugs

When reporting bugs, include:

1. **Environment**:
   ```bash
   # macOS version
   sw_vers
   
   # Swift version
   swift --version
   
   # Xcode version
   xcodebuild -version
   ```

2. **Steps to reproduce**:
   ```bash
   1. Create new project
   2. Add specific Podfile
   3. Run pod install
   4. Run PackagePilot
   5. See error
   ```

3. **Expected vs actual behavior**:
   ```
   Expected: Tool should detect SPM support for Alamofire
   Actual: Tool reports "no SPM evidence found"
   ```

4. **Error output**:
   ```bash
   # Include full error output
swift run PackagePilot -f Podfile -l Podfile.lock -p MyApp.xcodeproj 2>&1
   ```

### Bug Report Template

```markdown
## Bug Description
Brief description of the bug

## Steps to Reproduce
1. Step 1
2. Step 2
3. Step 3

## Expected Behavior
What should happen

## Actual Behavior
What actually happens

## Environment
- macOS: [version]
- Swift: [version]
- Xcode: [version]

## Additional Information
Any other relevant information
```

## 💡 Feature Requests

### Suggesting Features

When suggesting features:

1. **Describe the problem**:
   - What problem does this feature solve?
   - Why is this feature needed?

2. **Propose a solution**:
   - How should this feature work?
   - What should the API look like?

3. **Consider alternatives**:
   - Are there existing solutions?
   - What are the trade-offs?

### Feature Request Template

```markdown
## Problem
Description of the problem this feature would solve

## Proposed Solution
Description of the proposed solution

## Alternatives Considered
Other solutions that were considered

## Additional Context
Any other relevant information
```

## 📚 Documentation

### Updating Documentation

When adding new features, update:

1. **README.md**: Main documentation
2. **EXAMPLES.md**: Usage examples
3. **TROUBLESHOOTING.md**: Common issues
4. **Code comments**: Inline documentation

### Documentation Standards

- Use clear, concise language
- Include code examples
- Update all related documentation
- Test all code examples

## 🤝 Code Review

### Review Process

1. **Automated checks**:
   - Tests must pass
   - Code style must be consistent
   - Documentation must be updated

2. **Manual review**:
   - At least one maintainer must approve
   - All comments must be addressed

3. **Merge**:
   - Squash and merge for feature branches
   - Rebase and merge for documentation

### Review Guidelines

When reviewing code:

- Check for correctness
- Verify test coverage
- Ensure documentation is updated
- Look for potential issues
- Provide constructive feedback

## 🎯 Areas for Contribution

### High Priority

- [ ] Add support for more pod repositories
- [ ] Improve error handling and messages
- [ ] Add dry-run mode
- [ ] Add batch processing support
- [ ] Improve performance for large projects

### Medium Priority

- [ ] Add support for custom pod sources
- [ ] Add configuration file support
- [ ] Add progress indicators
- [ ] Add logging options
- [ ] Add CI/CD integration

### Low Priority

- [ ] Add GUI interface
- [ ] Add plugin system
- [ ] Add custom output formats
- [ ] Add internationalization

## 📞 Getting Help

### Questions and Discussion

- **GitHub Discussions**: For questions and general discussion
- **GitHub Issues**: For bugs and feature requests
- **Stack Overflow**: Tag with `packagepilot`

### Community Guidelines

- Be respectful and inclusive
- Help others when possible
- Follow the code of conduct
- Provide constructive feedback

---

**Thank you for contributing to PackagePilot!** 🎉

Your contributions help make the iOS development community better for everyone.
