import Foundation

enum CocoaPodsAPI {
    /// Fetch podspec JSON from CocoaPods CDN
    static func fetchPodspecJson(podName: String, version: String) -> [String: Any]? {
        guard let url = podspecURL(podName: podName, version: version) else { return nil }
        
        var data: Data?
        let sem = DispatchSemaphore(value: 0)
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.setValue("Pod2SPM/1.0", forHTTPHeaderField: "User-Agent")
        
        URLSession.shared.dataTask(with: req) { d, _, _ in
            data = d
            sem.signal()
        }.resume()
        _ = sem.wait(wallTimeout: .now() + .seconds(20))
        
        guard let d = data else { return nil }
        do {
            let obj = try JSONSerialization.jsonObject(with: d, options: []) as? [String: Any]
            return obj
        } catch {
            return nil
        }
    }
    
    static func podspecURL(podName: String, version: String) -> URL? {
        // Build hashed path like CDN uses: Specs/<a>/<b>/<c>/PodName/Version/PodName.podspec.json
        // The CDN organizes specs by the SHA of the pod name in the Specs repo; but a permissive fallback:
        // Try two heuristics:
        // 1) direct known pattern: compute the md5-based path is complicated. So attempt to list possible path formats:
        //    https://cdn.cocoapods.org/Specs/<firstChar>/<firstTwo>/<firstThree>/<PodName>/<Version>/<PodName>.podspec.json
        // Simpler practical approach: try to query the normalized path that often works: use the first char + second + third
        let normalized = podName
        let chars = Array(normalized)
        func tryPath(_ parts: [String]) -> URL? {
            let base = "https://cdn.cocoapods.org/Specs/\(parts.joined(separator: "/"))/\(normalized)/\(version)/\(normalized).podspec.json"
            return URL(string: base)
        }
        let p1 = [String(chars.prefix(1))]
        let p2 = [String(chars.prefix(1)), String(chars.dropFirst().prefix(1))]
        let p3 = [String(chars.prefix(1)), String(chars.dropFirst().prefix(1)), String(chars.dropFirst(2).prefix(1))]
        for p in [p3, p2, p1] {
            if let url = tryPath(p), url.host != nil { return url }
        }
        return nil
    }
    
    /// Fallback: fetch CocoaPods HTML page (https://cocoapods.org/pods/Name) and try to extract homepage/source and SPM support phrase.
    static func fetchCocoaPodsPage(podName: String) -> (html: String?, homepageURL: URL?, supportsSPM: Bool) {
        guard let url = URL(string: "https://cocoapods.org/pods/\(podName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? podName)") else {
            return (nil, nil, false)
        }
        var html: String?
        let sem = DispatchSemaphore(value: 0)
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.setValue("Pod2SPM/1.0", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { data, _, _ in
            if let d = data, let s = String(data: d, encoding: .utf8) { html = s }
            sem.signal()
        }.resume()
        _ = sem.wait(wallTimeout: .now() + .seconds(20))
        guard let page = html else { return (nil, nil, false) }
        // naive find homepage link
        var homepage: URL? = nil
        if let href = regexFind(page, pattern: #"<a[^>]+href="([^"]+)"[^>]*>\s*Homepage\s*</a>"#) ?? regexFind(page, pattern: #"https?://github\.com/[^/"']+/[^\s"'<]+"#) {
            homepage = URL(string: href)
        }
        let supports = page.lowercased().contains("swift package manager") || page.lowercased().contains("supports spm") || page.lowercased().contains("swift package")
        return (page, homepage, supports)
    }
    
    private static func regexFind(_ text: String, pattern: String) -> String? {
        do {
            let re = try NSRegularExpression(pattern: pattern, options: .caseInsensitive)
            let nsr = NSRange(text.startIndex..<text.endIndex, in: text)
            if let m = re.firstMatch(in: text, options: [], range: nsr), m.numberOfRanges >= 2 {
                return String(text[Range(m.range(at: 1), in: text)!])
            }
        } catch { }
        return nil
    }
}
