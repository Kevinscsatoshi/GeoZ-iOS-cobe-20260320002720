import Foundation

struct DynamicSupplyChain: Codable, Sendable {
    let id: String?
    let queryType: String?
    let queryInput: String?
    let name: String?
    let description: String?
    let centerNodeId: String?
    let nodes: [ChainNode]
    let edges: [ChainEdge]
    let events: [GraphEvent]?
    let generatedAt: String?
    let ttlMs: Int?
    let source: String?
    let pendingEnhancements: Bool?
    let focusCompany: FocusCompany?
}

struct GraphEvent: Codable, Sendable, Identifiable {
    let id: String
}

struct ChainNode: Codable, Sendable, Identifiable {
    let id: String
    let name: String
    let ticker: String?
    let exchange: String?
    let country: String?
    let countryName: String?
    let flag: String?
    let lat: Double?
    let lng: Double?
    let tier: Int
    let kind: String?
    let role: NodeRole?
    let roleLabel: String?
    let confidence: ConfidenceLevel
    let evidence: [Evidence]
    let sector: String?
    let segments: [String]?
    let industry: String?
    let priceType: String?
}

enum NodeRole: String, Codable, Sendable {
    case focus
    case competitor
    case supplier
    case commodity
    case customer
    case demandProxy = "demand-proxy"
    case region
    case segment
}

struct ChainEdge: Codable, Sendable, Identifiable {
    let id: String
    let fromId: String
    let toId: String
    let label: String?
    let relation: String?
    let relationLabel: String?
    let tier: Int
    let confidence: ConfidenceLevel
    let evidence: [Evidence]
    let weight: Double?

    private enum CodingKeys: String, CodingKey {
        case id
        case fromId = "from"
        case toId = "to"
        case label
        case relation
        case relationLabel
        case tier
        case confidence
        case evidence
        case weight
    }

    init(
        id: String,
        fromId: String,
        toId: String,
        label: String?,
        relation: String?,
        relationLabel: String?,
        tier: Int,
        confidence: ConfidenceLevel,
        evidence: [Evidence],
        weight: Double? = nil
    ) {
        self.id = id
        self.fromId = fromId
        self.toId = toId
        self.label = label
        self.relation = relation
        self.relationLabel = relationLabel
        self.tier = tier
        self.confidence = confidence
        self.evidence = evidence
        self.weight = weight
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let fromId = try container.decode(String.self, forKey: .fromId)
        let toId = try container.decode(String.self, forKey: .toId)
        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? "\(fromId)->\(toId)"
        self.fromId = fromId
        self.toId = toId
        self.label = try container.decodeIfPresent(String.self, forKey: .label)
        self.relation = try container.decodeIfPresent(String.self, forKey: .relation)
        self.relationLabel = try container.decodeIfPresent(String.self, forKey: .relationLabel)
        self.tier = try container.decodeIfPresent(Int.self, forKey: .tier) ?? 0
        self.confidence = try container.decodeIfPresent(ConfidenceLevel.self, forKey: .confidence) ?? .inferred
        self.evidence = try container.decodeIfPresent([Evidence].self, forKey: .evidence) ?? []
        self.weight = try container.decodeIfPresent(Double.self, forKey: .weight)
    }
}

struct FocusCompany: Codable, Sendable {
    let name: String
    let ticker: String?
}

enum ConfidenceLevel: String, Codable, Comparable, Sendable, CaseIterable {
    case confirmed
    case highConfidence = "high-confidence"
    case inferred
    case hypothesis

    private var rank: Int {
        switch self {
        case .confirmed: 4
        case .highConfidence: 3
        case .inferred: 2
        case .hypothesis: 1
        }
    }

    static func < (lhs: ConfidenceLevel, rhs: ConfidenceLevel) -> Bool {
        lhs.rank < rhs.rank
    }
}

struct Evidence: Codable, Sendable {
    let type: String
    let source: String
    let description: String
    let retrievedAt: String?
    let confidence: ConfidenceLevel?
    let freshnessScore: Double?
    let lastConfirmedAt: String?
}
