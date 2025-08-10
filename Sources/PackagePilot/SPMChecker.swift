import Foundation

struct PodCheckResult {
    let pod: PodDependency
    let cocoaPodsURL: URL?
    let isSPMSupported: Bool
    let packageURL: URL?
    let resolvedVersion: String?
    let matchedTag: String?
    let failureReason: String?
}

enum SPMChecker {
    static func checkPod(_ pod: PodDependency, resolved: String?) -> PodCheckResult {
        print("🔍 Checking SPM compatibility for \(pod.name)...")
        
        // For now, let's use a more reliable approach: check if the pod has a GitHub repository
        // and if it supports SPM by looking for Package.swift
        print("  🔍 Checking GitHub repository...")
        
        // Try to find the repository URL by checking common patterns
        let possibleRepos = generatePossibleRepoURLs(for: pod.name)
        
        for repoURL in possibleRepos {
            print("  🔍 Trying repository: \(repoURL)")
            
            // Check if Package.swift exists in the repository
            let repoHasPackage = GitHubHelper.checkRepoHasPackageSwift(repoURL: repoURL, tag: resolved)
            if repoHasPackage {
                print("  ✅ Found Package.swift in \(repoURL)")
                // Try to match tag
                let matched = resolved.flatMap { GitHubHelper.matchTag(for: repoURL, resolvedVersion: $0) }
                print("  🔍 Matched tag: \(matched ?? "none")")
                return PodCheckResult(pod: pod, cocoaPodsURL: podCocoaURL(pod.name), isSPMSupported: true, packageURL: repoURL, resolvedVersion: resolved, matchedTag: matched, failureReason: nil)
            }
        }
        
        // Fallback to CocoaPods page scraping
        print("  🔍 Checking CocoaPods page...")
        let page = CocoaPodsAPI.fetchCocoaPodsPage(podName: pod.name)
        if let homepage = page.homepageURL, page.supportsSPM {
            print("  ✅ Found homepage with SPM support: \(homepage)")
            let tag = resolved.flatMap { GitHubHelper.matchTag(for: homepage, resolvedVersion: $0) }
            return PodCheckResult(pod: pod, cocoaPodsURL: podCocoaURL(pod.name), isSPMSupported: true, packageURL: homepage, resolvedVersion: resolved, matchedTag: tag, failureReason: nil)
        } else {
            print("  ❌ No SPM support found on CocoaPods page")
        }
        
        print("  ❌ No SPM evidence found through any method")
        return PodCheckResult(pod: pod, cocoaPodsURL: podCocoaURL(pod.name), isSPMSupported: false, packageURL: nil, resolvedVersion: resolved, matchedTag: nil, failureReason: "no SPM evidence found")
    }
    
    private static func generatePossibleRepoURLs(for podName: String) -> [URL] {
        // Common patterns for popular pods
        let commonPatterns = [
            "https://github.com/\(podName)/\(podName)",
            "https://github.com/\(podName.capitalized)/\(podName.capitalized)",
            "https://github.com/\(podName.capitalized)/\(podName)",
            "https://github.com/\(podName)/\(podName.capitalized)"
        ]
        
        // Special cases for known pods
        let specialCases: [String: String] = [
            "Alamofire": "https://github.com/Alamofire/Alamofire",
            "SnapKit": "https://github.com/SnapKit/SnapKit",
            "Kingfisher": "https://github.com/onevcat/Kingfisher",
            "RxSwift": "https://github.com/ReactiveX/RxSwift"
        ]
        
        var urls: [URL] = []
        
        // Add special cases first
        if let specialURL = specialCases[podName] {
            urls.append(URL(string: specialURL)!)
        }
        
        // Add common patterns
        for pattern in commonPatterns {
            if let url = URL(string: pattern) {
                urls.append(url)
            }
        }
        
        return urls
    }
    
    private static func podCocoaURL(_ podName: String) -> URL? {
        return URL(string: "https://cocoapods.org/pods/\(podName)")
    }
}
