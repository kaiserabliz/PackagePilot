import Foundation

enum GitHubHelper {
    /// Optional token to avoid rate-limit; look for env var GITHUB_TOKEN
    static var authToken: String? { ProcessInfo.processInfo.environment["GITHUB_TOKEN"] }
    
    /// If repo is GitHub (https://github.com/owner/repo), query tags for a version that matches resolvedVersion
    static func matchTag(for repoURL: URL, resolvedVersion: String) -> String? {
        guard let (owner, repo) = parseGitHub(ownerAndRepoFrom: repoURL) else { return nil }
        // GitHub list tags endpoint
        let urlString = "https://api.github.com/repos/\(owner)/\(repo)/tags?per_page=100"
        guard let url = URL(string: urlString) else { return nil }
        
        var req = URLRequest(url: url, timeoutInterval: 20)
        if let token = authToken { req.setValue("token \(token)", forHTTPHeaderField: "Authorization") }
        req.setValue("Pod2SPM/1.0", forHTTPHeaderField: "User-Agent")
        
        var dataOut: Data?
        let sem = DispatchSemaphore(value: 0)
        URLSession.shared.dataTask(with: req) { data, _, _ in dataOut = data; sem.signal() }.resume()
        _ = sem.wait(wallTimeout: .now() + .seconds(30))
        guard let data = dataOut,
              let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [[String:Any]] else { return nil }
        
        // tags are objects with "name": "v1.2.3"
        // Try to find exact match first: version or "v" + version
        for tag in json {
            if let name = tag["name"] as? String {
                if name == resolvedVersion || name == "v\(resolvedVersion)" { return name }
            }
        }
        // fallback: find tag that contains version substring
        for tag in json {
            if let name = tag["name"] as? String, name.contains(resolvedVersion) { return name }
        }
        return nil
    }
    
    static func parseGitHub(ownerAndRepoFrom url: URL) -> (String, String)? {
        guard let host = url.host, host.contains("github.com") else { return nil }
        let parts = url.path.split(separator: "/").map { String($0) }.filter { !$0.isEmpty }
        if parts.count >= 2 {
            return (parts[0], parts[1].replacingOccurrences(of: ".git", with: ""))
        }
        return nil
    }
    
    /// Check if repository has a Package.swift reachable at default tag (using raw.githubusercontent)
    static func checkRepoHasPackageSwift(repoURL: URL, tag: String?) -> Bool {
        // Only attempt for github repos, try raw URL paths for tag then default branch
        guard let (owner, repo) = parseGitHub(ownerAndRepoFrom: repoURL) else { return false }
        
        // First, try to get the default branch from GitHub API
        let defaultBranch = getDefaultBranch(owner: owner, repo: repo)
        
        let tries: [String] = {
            if let t = tag { return [t, defaultBranch] }
            return [defaultBranch]
        }()
        
        for t in tries {
            if let raw = URL(string: "https://raw.githubusercontent.com/\(owner)/\(repo)/\(t)/Package.swift") {
                let sem = DispatchSemaphore(value: 0)
                var ok = false
                var req = URLRequest(url: raw, timeoutInterval: 10)
                req.setValue("Pod2SPM/1.0", forHTTPHeaderField: "User-Agent")
                URLSession.shared.dataTask(with: req) { data, res, _ in
                    if let http = res as? HTTPURLResponse, http.statusCode == 200, data != nil {
                        ok = true
                    }
                    sem.signal()
                }.resume()
                _ = sem.wait(wallTimeout: .now() + .seconds(10))
                if ok { return true }
            }
        }
        return false
    }
    
    /// Get the default branch for a GitHub repository
    private static func getDefaultBranch(owner: String, repo: String) -> String {
        let urlString = "https://api.github.com/repos/\(owner)/\(repo)"
        guard let url = URL(string: urlString) else { return "main" }
        
        var req = URLRequest(url: url, timeoutInterval: 15)
        if let token = authToken { req.setValue("token \(token)", forHTTPHeaderField: "Authorization") }
        req.setValue("Pod2SPM/1.0", forHTTPHeaderField: "User-Agent")
        
        var dataOut: Data?
        let sem = DispatchSemaphore(value: 0)
        URLSession.shared.dataTask(with: req) { data, _, _ in dataOut = data; sem.signal() }.resume()
        _ = sem.wait(wallTimeout: .now() + .seconds(15))
        
        guard let data = dataOut,
              let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
              let defaultBranch = json["default_branch"] as? String else { 
            return "main" // fallback to main
        }
        
        return defaultBranch
    }
}
