import Foundation

enum Migrator {
    static func migrate(projectPath: String, results: [PodCheckResult]) throws {
        let pkgPath = "Package.swift"
        var basePackage: String
        
        if FileManager.default.fileExists(atPath: pkgPath) {
            basePackage = try String(contentsOfFile: pkgPath)
        } else {
            basePackage = """
            // swift-tools-version:5.7
            import PackageDescription

            let package = Package(
                name: "ConvertedFromCocoapods",
                platforms: [.iOS(.v13)],
                products: [
                    .library(name: "ConvertedFromCocoapods", targets: ["ConvertedFromCocoapods"]),
                ],
                dependencies: [
                ],
                targets: [
                    .target(name: "ConvertedFromCocoapods", dependencies: [])
                ]
            )
            """
        }
        
        // Build dependencies
        var depLines: [String] = []
        for r in results {
            guard let url = r.packageURL else {
                print("⚠️ No package URL for \(r.pod.name) — skipping")
                continue
            }
            // choose requirement: exact tag if available, otherwise from: resolvedVersion (approx)
            if let tag = r.matchedTag {
                // exact revision is possible but SPM dependency using exact git revision is .exact("v1.2.3") is not valid; we can use .revision("...") but recommended is use .upToNextMajor(from:)
                // We'll add a comment and best-effort 'from' using the tag numeric part
                let ver = tag.trimmingCharacters(in: CharacterSet(charactersIn: "v"))
                depLines.append(#".package(url: "\#(url.absoluteString)", from: "\#(ver)"),"#)
            } else if let ver = r.resolvedVersion {
                // try to use the resolved version
                depLines.append(#".package(url: "\#(url.absoluteString)", from: "\#(ver)"),"#)
            } else {
                depLines.append(#".package(url: "\#(url.absoluteString)", .branch("main")),"#)
            }
        }
        
        // naive insert: replace first occurrence of "dependencies: [" ... "]," block
        if depLines.isEmpty {
            print("No dependencies to add.")
        } else {
            if let depsRangeStart = basePackage.range(of: "dependencies: [") {
                // find where to insert before the closing '],' of the dependencies array
                if let afterRange = basePackage.range(of: "],", range: depsRangeStart.upperBound..<basePackage.endIndex) {
                    let before = basePackage[..<afterRange.lowerBound]
                    let after = basePackage[afterRange.lowerBound...]
                    let depsText = depLines.map { "        \($0)" }.joined(separator: "\n")
                    basePackage = String(before) + "\n" + depsText + "\n" + String(after)
                } else {
                    // fallback append
                    let depsText = depLines.map { "        \($0)" }.joined(separator: "\n")
                    basePackage += "\n    dependencies: [\n\(depsText)\n    ],\n"
                }
            } else {
                // append dependencies block
                let depsText = depLines.map { "        \($0)" }.joined(separator: "\n")
                basePackage += "\n// Added dependencies\nlet added = [\n\(depsText)\n]\n"
            }
            try basePackage.write(toFile: pkgPath, atomically: true, encoding: .utf8)
            print("Wrote/updated \(pkgPath)")
        }
        
        print("Do you want to remove CocoaPods artifacts (Podfile, Podfile.lock, *.xcworkspace)? (y/n)")
        if let ans = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), ans == "y" {
            try? FileManager.default.removeItem(atPath: "Podfile")
            try? FileManager.default.removeItem(atPath: "Podfile.lock")
            if let items = try? FileManager.default.contentsOfDirectory(atPath: ".") {
                for it in items where it.hasSuffix(".xcworkspace") { try? FileManager.default.removeItem(atPath: it) }
            }
            print("Removed Podfile, Podfile.lock, and workspaces found in current folder.")
        } else {
            print("Left CocoaPods artifacts in place.")
        }
        
        // Final instructions
        print("""
        Next steps:
        1) Open Xcode -> File -> Swift Packages -> Add Package Dependency to add each package URL if Xcode didn't auto-attach them.
        2) Replace Pod imports if necessary and run tests.
        """)
    }
}
