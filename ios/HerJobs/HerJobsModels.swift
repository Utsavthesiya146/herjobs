import Foundation

enum ApplicationStage: String, Codable, CaseIterable, Identifiable {
    case interested = "Interested"
    case applied = "Applied"
    case interview = "Interview"
    case offer = "Offer"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .interested: return "bookmark.fill"
        case .applied: return "paperplane.fill"
        case .interview: return "calendar.badge.clock"
        case .offer: return "checkmark.seal.fill"
        }
    }
}

struct JobListing: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let category: String
    let jobType: String
    let location: String
    let salary: String
    let experience: String
    let vacancies: String
    let postedAgo: String
    let detailUrl: String
    let companyUrl: String
    let companyLogoUrl: String
}

struct JobDetailInfo: Hashable {
    let overviewPairs: [(label: String, value: String)]
    let descriptionText: String

    static func == (lhs: JobDetailInfo, rhs: JobDetailInfo) -> Bool {
        lhs.descriptionText == rhs.descriptionText && lhs.overviewPairs.count == rhs.overviewPairs.count
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(descriptionText)
        hasher.combine(overviewPairs.count)
    }
}

struct JobSubCategoryItem: Identifiable, Codable, Hashable {
    var id: String { "\(parentCatCode)-\(name)" }
    let parentCatCode: String
    let name: String
    let count: Int
}

struct JobCategoryItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let count: Int
    let url: String
    let subcategories: [JobSubCategoryItem]
}

struct TrackedApplication: Identifiable, Codable, Hashable {
    let id: String
    var job: JobListing
    var stage: ApplicationStage
    var notes: String
    var interviewDate: Date?
    var updatedAt: Date
}

struct ResumeExperienceItem: Identifiable, Codable, Hashable {
    var id = UUID().uuidString
    var role: String
    var company: String
    var duration: String
    var details: String
}

struct ResumeEducationItem: Identifiable, Codable, Hashable {
    var id = UUID().uuidString
    var degree: String
    var institution: String
    var year: String
}

struct NativeResumeDraft: Codable {
    var fullName: String = ""
    var headline: String = ""
    var email: String = ""
    var phone: String = ""
    var location: String = ""
    var summary: String = ""
    var skills: [String] = []
    var experiences: [ResumeExperienceItem] = []
    var education: [ResumeEducationItem] = []

    var completionScore: Int {
        var points = 0
        if !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { points += 20 }
        if !headline.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { points += 15 }
        if !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { points += 15 }
        if !summary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { points += 15 }
        if !skills.isEmpty { points += 15 }
        if !experiences.isEmpty { points += 10 }
        if !education.isEmpty { points += 10 }
        return points
    }
}

struct PortalDestination: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let url: URL
}
