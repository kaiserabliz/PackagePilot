import Foundation

enum PodfileLockParser {
    static func parse(from path: String) throws -> [String: String] {
        let content = try String(contentsOfFile: path)
        return parseContent(content)
    }
    
    static func parseContent(_ content: String) -> [String: String] {
        var resolvedVersions: [String: String] = [:]
        
        // Parse PODS section to extract resolved versions
        let lines = content.components(separatedBy: .newlines)
        var inPodsSection = false
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            if trimmed == "PODS:" {
                inPodsSection = true
                continue
            }
            
            if inPodsSection {
                if trimmed.hasPrefix("DEPENDENCIES:") {
                    break
                }
                
                // Match pattern: "- PodName (Version)" or " - PodName (Version)" or "  - PodName (Version)"
                if trimmed.hasPrefix("- ") || trimmed.hasPrefix(" - ") || trimmed.hasPrefix("  - ") {
                    let podInfo = trimmed.dropFirst(trimmed.hasPrefix("  - ") ? 4 : (trimmed.hasPrefix(" - ") ? 3 : 2)) // Remove appropriate prefix
                    
                    if let openParen = podInfo.firstIndex(of: "("),
                       let _ = podInfo.lastIndex(of: ")") {
                        let name = String(podInfo[..<openParen]).trimmingCharacters(in: .whitespaces)
                        let version = String(podInfo[openParen...].dropFirst().dropLast()).trimmingCharacters(in: .whitespaces)
                        resolvedVersions[name] = version
                    }
                }
            }
        }
        return resolvedVersions
    }
}
