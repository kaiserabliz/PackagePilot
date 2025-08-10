import Foundation

struct PodDependency {
    let name: String
    let versionRequirement: String?
}

enum PodfileParser {
    static func parse(from path: String) throws -> [PodDependency] {
        let content = try String(contentsOfFile: path)
        return parseContent(content)
    }
    
    static func parseContent(_ content: String) -> [PodDependency] {
        // Regex to match pod declarations: pod 'Name' or pod 'Name', 'Version'
        let regex = try! NSRegularExpression(pattern: #"pod\s+'([^']+)'(?:,\s*'([^']+)')?"#)
        let matches = regex.matches(in: content, range: NSRange(content.startIndex..., in: content))
        
        return matches.map { match in
            let name = Range(match.range(at: 1), in: content).map { String(content[$0]) } ?? ""
            let version = Range(match.range(at: 2), in: content).map { String(content[$0]) }
            return PodDependency(name: name, versionRequirement: version)
        }
    }
}
