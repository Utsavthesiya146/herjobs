import Foundation
import UIKit
import UserNotifications

@MainActor
final class HerJobsDataStore: ObservableObject {

    @Published var featuredJobs: [JobListing] = []
    @Published var directoryJobs: [JobListing] = []
    @Published var categories: [JobCategoryItem] = []
    @Published var savedJobs: [JobListing] = []
    @Published var trackedApplications: [TrackedApplication] = []
    @Published var resumeDraft: NativeResumeDraft = NativeResumeDraft()

    @Published var isLoadingJobs = false
    @Published var isLoadingMoreJobs = false
    @Published var isLoadingCategories = false
    @Published var canLoadMoreJobs = true
    @Published var lastErrorMessage: String?

    private var currentOffset = 0
    private let pageSize = 10

    private enum StoreKey {
        static let cachedJobs = "herjobs_native_cached_jobs_v1"
        static let cachedCategories = "herjobs_native_cached_categories_v1"
        static let savedJobs = "herjobs_native_saved_jobs_v1"
        static let trackedApps = "herjobs_native_tracked_apps_v1"
        static let resumeDraft = "herjobs_native_resume_draft_v1"
    }

    init() {
        loadLocalState()
    }

    // MARK: - Local Persistence

    private func loadLocalState() {
        let defaults = UserDefaults.standard
        let decoder = JSONDecoder()

        if let data = defaults.data(forKey: StoreKey.cachedJobs),
           let decoded = try? decoder.decode([JobListing].self, from: data) {
            featuredJobs = decoded
            directoryJobs = decoded
        }
        if let data = defaults.data(forKey: StoreKey.cachedCategories),
           let decoded = try? decoder.decode([JobCategoryItem].self, from: data) {
            categories = decoded
        }
        if let data = defaults.data(forKey: StoreKey.savedJobs),
           let decoded = try? decoder.decode([JobListing].self, from: data) {
            savedJobs = decoded
        }
        if let data = defaults.data(forKey: StoreKey.trackedApps),
           let decoded = try? decoder.decode([TrackedApplication].self, from: data) {
            trackedApplications = decoded
        }
        if let data = defaults.data(forKey: StoreKey.resumeDraft),
           let decoded = try? decoder.decode(NativeResumeDraft.self, from: data) {
            resumeDraft = decoded
        }
    }

    private func persist<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func saveResumeDraft() {
        persist(resumeDraft, key: StoreKey.resumeDraft)
    }

    func clearLocalCache() {
        UserDefaults.standard.removeObject(forKey: StoreKey.cachedJobs)
        UserDefaults.standard.removeObject(forKey: StoreKey.cachedCategories)
    }

    // MARK: - Saved Jobs & Application Tracker

    func isSaved(_ job: JobListing) -> Bool {
        savedJobs.contains(where: { $0.id == job.id })
    }

    func toggleSave(_ job: JobListing) {
        if let idx = savedJobs.firstIndex(where: { $0.id == job.id }) {
            savedJobs.remove(at: idx)
        } else {
            savedJobs.insert(job, at: 0)
        }
        persist(savedJobs, key: StoreKey.savedJobs)
    }

    func trackedStage(for job: JobListing) -> ApplicationStage? {
        trackedApplications.first(where: { $0.id == job.id })?.stage
    }

    func trackedItem(for job: JobListing) -> TrackedApplication? {
        trackedApplications.first(where: { $0.id == job.id })
    }

    func upsertTrackedApplication(job: JobListing, stage: ApplicationStage, notes: String? = nil, interviewDate: Date? = nil) {
        if let idx = trackedApplications.firstIndex(where: { $0.id == job.id }) {
            trackedApplications[idx].stage = stage
            if let notes = notes {
                trackedApplications[idx].notes = notes
            }
            if let interviewDate = interviewDate {
                trackedApplications[idx].interviewDate = interviewDate
            }
            trackedApplications[idx].updatedAt = Date()
        } else {
            let item = TrackedApplication(
                id: job.id,
                job: job,
                stage: stage,
                notes: notes ?? "",
                interviewDate: interviewDate,
                updatedAt: Date()
            )
            trackedApplications.insert(item, at: 0)
        }
        persist(trackedApplications, key: StoreKey.trackedApps)
    }

    func removeTrackedApplication(id: String) {
        trackedApplications.removeAll { $0.id == id }
        persist(trackedApplications, key: StoreKey.trackedApps)
    }

    // MARK: - Native Local Interview Reminders

    func scheduleInterviewReminder(for job: JobListing, at date: Date, completion: @escaping (Bool, String) -> Void) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                DispatchQueue.main.async { completion(false, error.localizedDescription) }
                return
            }
            guard granted else {
                DispatchQueue.main.async {
                    completion(false, "Notification permission is turned off. Enable notifications in Settings to set reminders.")
                }
                return
            }

            let content = UNMutableNotificationContent()
            content.title = "HerJobs Interview Reminder"
            content.body = "\(job.title) (\(job.location))"
            content.sound = .default

            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: "herjobs-interview-\(job.id)", content: content, trigger: trigger)

            center.add(request) { addError in
                DispatchQueue.main.async {
                    if let addError = addError {
                        completion(false, addError.localizedDescription)
                    } else {
                        completion(true, "Reminder set for \(DateFormatter.localizedString(from: date, dateStyle: .medium, timeStyle: .short)).")
                    }
                }
            }
        }
    }

    // MARK: - Live Network Sync with herjobs.in

    func loadInitialDataIfNeeded() async {
        if featuredJobs.isEmpty {
            await refreshAllJobs()
        }
        if categories.isEmpty {
            await refreshCategories()
        }
    }

    func refreshAllJobs() async {
        guard !isLoadingJobs else { return }
        isLoadingJobs = true
        lastErrorMessage = nil
        currentOffset = 0
        canLoadMoreJobs = true

        defer { isLoadingJobs = false }

        do {
            async let filteredTask = fetchFilteredJobs(query: "", location: "")
            async let pageTask = fetchPagedJobs(offset: 0)
            let (filtered, paged) = try await (filteredTask, pageTask)

            var merged: [JobListing] = []
            var seen = Set<String>()
            for job in filtered + paged {
                if seen.insert(job.id).inserted {
                    merged.append(job)
                }
            }

            if !merged.isEmpty {
                directoryJobs = merged
                featuredJobs = Array(merged.prefix(12))
                currentOffset = pageSize
                persist(merged, key: StoreKey.cachedJobs)
            }
        } catch {
            if directoryJobs.isEmpty {
                lastErrorMessage = "Unable to connect to HerJobs right now. Pull to refresh."
            }
        }
    }

    func loadMoreJobs() async {
        guard !isLoadingMoreJobs, canLoadMoreJobs else { return }
        isLoadingMoreJobs = true
        defer { isLoadingMoreJobs = false }

        do {
            let nextBatch = try await fetchPagedJobs(offset: currentOffset)
            if nextBatch.isEmpty {
                canLoadMoreJobs = false
                return
            }
            var seen = Set(directoryJobs.map(\.id))
            var added = 0
            for job in nextBatch where seen.insert(job.id).inserted {
                directoryJobs.append(job)
                added += 1
            }
            currentOffset += pageSize
            if added == 0 {
                canLoadMoreJobs = false
            }
        } catch {
            canLoadMoreJobs = false
        }
    }

    func searchLiveJobs(query: String, location: String = "") async -> [JobListing] {
        do {
            return try await fetchFilteredJobs(query: query, location: location)
        } catch {
            return []
        }
    }

    func refreshCategories() async {
        guard !isLoadingCategories else { return }
        isLoadingCategories = true
        defer { isLoadingCategories = false }

        guard let url = URL(string: "https://herjobs.in/categories") else { return }
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 20
            let (data, _) = try await URLSession.shared.data(for: request)
            if let html = String(data: data, encoding: .utf8) {
                let parsed = Self.parseCategories(from: html)
                if !parsed.isEmpty {
                    categories = parsed
                    persist(parsed, key: StoreKey.cachedCategories)
                }
            }
        } catch {
            // Keep cached categories if offline
        }
    }

    func fetchJobsForCategory(catCode: String, categoryName: String = "") async -> [JobListing] {
        var collected: [JobListing] = []
        var seen = Set<String>()

        if let url = URL(string: "https://herjobs.in/Jobs/category/\(catCode)") {
            var request = URLRequest(url: url)
            request.timeoutInterval = 20
            if let (data, _) = try? await URLSession.shared.data(for: request),
               let html = String(data: data, encoding: .utf8) {
                for job in Self.parseJobCards(from: html) where seen.insert(job.id).inserted {
                    collected.append(job)
                }
            }
        }

        if collected.isEmpty, !categoryName.isEmpty,
           let liveMatches = try? await fetchFilteredJobs(query: categoryName, location: "") {
            for job in liveMatches where seen.insert(job.id).inserted {
                collected.append(job)
            }
        }
        return collected
    }

    func fetchJobDetail(for job: JobListing) async -> JobDetailInfo? {
        guard let url = URL(string: job.detailUrl) else { return nil }
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 20
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let html = String(data: data, encoding: .utf8) else { return nil }
            return Self.parseJobDetail(from: html)
        } catch {
            return nil
        }
    }

    private func fetchPagedJobs(offset: Int) async throws -> [JobListing] {
        let urlString = offset == 0 ? "https://herjobs.in/jobs" : "https://herjobs.in/jobs/all_jobs/\(offset)"
        guard let url = URL(string: urlString) else { return [] }
        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        let (data, _) = try await URLSession.shared.data(for: request)
        guard let html = String(data: data, encoding: .utf8) else { return [] }
        return Self.parseJobCards(from: html)
    }

    private func fetchFilteredJobs(query: String, location: String) async throws -> [JobListing] {
        guard let url = URL(string: "https://herjobs.in/Jobs/get_filtered_data") else { return [] }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        var components = URLComponents()
        var items: [URLQueryItem] = []
        if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            items.append(URLQueryItem(name: "search", value: query))
        }
        if !location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            items.append(URLQueryItem(name: "job_location", value: location))
        }
        components.queryItems = items
        request.httpBody = components.percentEncodedQuery?.data(using: .utf8)

        let (data, _) = try await URLSession.shared.data(for: request)
        guard let html = String(data: data, encoding: .utf8) else { return [] }
        return Self.parseJobCards(from: html)
    }

    // MARK: - Native PDF Resume Renderer (UIKit CoreGraphics)

    func generateResumePDF() -> URL? {
        let draft = resumeDraft
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8) // A4
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let fileName = (draft.fullName.isEmpty ? "HerJobs-Resume" : draft.fullName.replacingOccurrences(of: " ", with: "-")) + ".pdf"
        let outputURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        let brandPink = UIColor(red: 237 / 255, green: 45 / 255, blue: 123 / 255, alpha: 1.0)
        let darkInk = UIColor(red: 15 / 255, green: 23 / 255, blue: 42 / 255, alpha: 1.0)
        let mutedInk = UIColor(red: 71 / 255, green: 85 / 255, blue: 105 / 255, alpha: 1.0)

        do {
            try renderer.writePDF(to: outputURL) { context in
                context.beginPage()
                let margin: CGFloat = 44
                let contentWidth = pageRect.width - (margin * 2)
                var y: CGFloat = 44

                func ensureSpace(_ needed: CGFloat) {
                    if y + needed > pageRect.height - 44 {
                        context.beginPage()
                        y = 44
                    }
                }

                func drawText(_ text: String, font: UIFont, color: UIColor, x: CGFloat = margin, width: CGFloat = contentWidth, spacingAfter: CGFloat = 6) {
                    guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
                    let bounding = (text as NSString).boundingRect(
                        with: CGSize(width: width, height: .greatestFiniteMagnitude),
                        options: [.usesLineFragmentOrigin, .usesFontLeading],
                        attributes: attrs,
                        context: nil
                    )
                    ensureSpace(bounding.height + spacingAfter)
                    (text as NSString).draw(
                        in: CGRect(x: x, y: y, width: width, height: ceil(bounding.height)),
                        withAttributes: attrs
                    )
                    y += ceil(bounding.height) + spacingAfter
                }

                func drawSectionHeader(_ title: String) {
                    ensureSpace(34)
                    y += 8
                    drawText(title.uppercased(), font: .boldSystemFont(ofSize: 11.5), color: brandPink, spacingAfter: 4)
                    let linePath = UIBezierPath()
                    linePath.move(to: CGPoint(x: margin, y: y))
                    linePath.addLine(to: CGPoint(x: pageRect.width - margin, y: y))
                    brandPink.withAlphaComponent(0.25).setStroke()
                    linePath.lineWidth = 1
                    linePath.stroke()
                    y += 8
                }

                // Accent Top Bar
                brandPink.setFill()
                UIBezierPath(rect: CGRect(x: 0, y: 0, width: pageRect.width, height: 8)).fill()

                let displayName = draft.fullName.isEmpty ? "Candidate Name" : draft.fullName
                drawText(displayName, font: .boldSystemFont(ofSize: 24), color: darkInk, spacingAfter: 4)

                if !draft.headline.isEmpty {
                    drawText(draft.headline, font: .systemFont(ofSize: 13.5, weight: .semibold), color: brandPink, spacingAfter: 6)
                }

                let contactParts = [draft.email, draft.phone, draft.location].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
                if !contactParts.isEmpty {
                    drawText(contactParts.joined(separator: "  •  "), font: .systemFont(ofSize: 11), color: mutedInk, spacingAfter: 10)
                }

                if !draft.summary.isEmpty {
                    drawSectionHeader("Professional Summary")
                    drawText(draft.summary, font: .systemFont(ofSize: 11.5), color: darkInk, spacingAfter: 6)
                }

                if !draft.skills.isEmpty {
                    drawSectionHeader("Key Skills")
                    drawText(draft.skills.joined(separator: "  •  "), font: .systemFont(ofSize: 11.5, weight: .medium), color: darkInk, spacingAfter: 6)
                }

                if !draft.experiences.isEmpty {
                    drawSectionHeader("Work Experience")
                    for exp in draft.experiences {
                        let header = [exp.role, exp.company].filter { !$0.isEmpty }.joined(separator: " — ")
                        drawText(header, font: .boldSystemFont(ofSize: 12), color: darkInk, spacingAfter: 2)
                        if !exp.duration.isEmpty {
                            drawText(exp.duration, font: .systemFont(ofSize: 10.5), color: mutedInk, spacingAfter: 3)
                        }
                        if !exp.details.isEmpty {
                            drawText(exp.details, font: .systemFont(ofSize: 11), color: darkInk, spacingAfter: 8)
                        }
                    }
                }

                if !draft.education.isEmpty {
                    drawSectionHeader("Education")
                    for edu in draft.education {
                        let header = [edu.degree, edu.institution].filter { !$0.isEmpty }.joined(separator: " — ")
                        drawText(header, font: .boldSystemFont(ofSize: 12), color: darkInk, spacingAfter: 2)
                        if !edu.year.isEmpty {
                            drawText(edu.year, font: .systemFont(ofSize: 10.5), color: mutedInk, spacingAfter: 6)
                        }
                    }
                }
            }
            return outputURL
        } catch {
            return nil
        }
    }

    // MARK: - HTML Parsers

    nonisolated static func parseJobCards(from html: String) -> [JobListing] {
        var results: [JobListing] = []
        let chunks = html.components(separatedBy: "<div class=\"feature-card2\">")
        guard chunks.count > 1 else { return [] }

        for rawChunk in chunks.dropFirst() {
            let chunk = String(rawChunk.prefix(4000))
            guard let linkMatch = firstMatch(#"<h5>\s*<a[^>]*href="([^"]*jobs/details/[^"]+)"[^>]*>([\s\S]*?)</a>"#, in: chunk) else {
                continue
            }

            let detailUrl = cleanText(linkMatch[1])
            let title = cleanText(linkMatch[2])
            let slugCode = URL(string: detailUrl)?.lastPathComponent.components(separatedBy: "-").first ?? UUID().uuidString
            let jobCode = firstMatch(#"save_jobs\('([^']+)'\)"#, in: chunk)?[1] ?? slugCode

            let category = firstMatch(#"font-size:\s*14px;">\s*<span>([^<]+)"#, in: chunk).map { cleanText($0[1]) } ?? "General"
            let companyLinkMatch = firstMatch(#"<a[^>]*href="([^"]*employer/details/[^"]*)"[^>]*>([\s\S]*?)</a>"#, in: chunk)
            let companyUrl = companyLinkMatch.map { cleanText($0[1]) } ?? ""
            let jobType = companyLinkMatch.map { cleanText($0[2]) } ?? "Full Time"
            let logoUrl = firstMatch(#"<div class="logo">[\s\S]*?<img[^>]*src="([^"]+)""#, in: chunk).map { cleanText($0[1]) } ?? ""

            let location = extractLabeledValue("Location:", in: chunk) ?? "India"
            let salary = extractLabeledValue("Salary:", in: chunk) ?? "As per company norms"
            let vacancies = extractLabeledValue("Vacancies:", in: chunk) ?? "1"
            let experience = extractLabeledValue("Experience:", in: chunk) ?? "0 - 1 year"
            let posted = firstMatch(#"<span class="time">\s*([\s\S]*?)</span>"#, in: chunk).map { cleanText($0[1]) } ?? "Recently"

            results.append(JobListing(
                id: jobCode,
                title: title,
                category: category,
                jobType: jobType.isEmpty ? "Full Time" : jobType,
                location: location,
                salary: salary,
                experience: experience,
                vacancies: vacancies,
                postedAgo: posted,
                detailUrl: detailUrl,
                companyUrl: companyUrl,
                companyLogoUrl: logoUrl
            ))
        }
        return results
    }

    nonisolated static func parseCategories(from html: String) -> [JobCategoryItem] {
        var results: [JobCategoryItem] = []
        let pattern = #"<a[^>]*href="([^"]*Jobs/category/([^"/"]+))"[^>]*>\s*<h4[^>]*>([\s\S]*?)</h4>\s*</a>([\s\S]*?)(?=<div class="col-md-12">|<footer|$)"#
        let matches = allMatches(pattern, in: html)

        for match in matches {
            let url = cleanText(match[1])
            let catCode = cleanText(match[2])
            let headerRaw = cleanText(match[3])
            let (name, count) = splitTitleAndCount(headerRaw)

            let body = match[4]
            let subMatches = allMatches(#"<h6[^>]*>([\s\S]*?)</h6>"#, in: body)
            let subs = subMatches.map { sub -> JobSubCategoryItem in
                let (subName, subCount) = splitTitleAndCount(cleanText(sub[1]))
                return JobSubCategoryItem(parentCatCode: catCode, name: subName, count: subCount)
            }

            if !name.isEmpty {
                results.append(JobCategoryItem(id: catCode, name: name, count: count, url: url, subcategories: subs))
            }
        }
        return results
    }

    nonisolated static func parseJobDetail(from html: String) -> JobDetailInfo {
        var pairs: [(String, String)] = []
        let overviewMatches = allMatches(#"<li>\s*(?:<p[^>]*>)?\s*<span class="title">([^<]+)</span>([\s\S]*?)(?:</p>)?\s*</li>"#, in: html)
        for m in overviewMatches {
            let label = cleanText(m[1]).replacingOccurrences(of: ":", with: "")
            let value = cleanText(m[2]).trimmingCharacters(in: CharacterSet(charactersIn: " ."))
            if !label.isEmpty && !value.isEmpty && !pairs.contains(where: { $0.0 == label }) {
                pairs.append((label, value))
            }
        }

        var description = ""
        if let descMatch = firstMatch(#"<div class="job-description">([\s\S]*?)(?=<div class="job-share-area|<div class="row">\s*<div class="col-md-6">\s*<div class="job-share)"#, in: html) {
            var raw = descMatch[1]
            raw = raw.replacingOccurrences(of: #"<h4[^>]*>[\s\S]*?</h4>"#, with: "", options: .regularExpression)
            raw = raw.replacingOccurrences(of: #"(?i)<br\s*/?>"#, with: "\n", options: .regularExpression)
            raw = raw.replacingOccurrences(of: #"(?i)</(p|div|li|h[1-6])>"#, with: "\n", options: .regularExpression)
            raw = raw.replacingOccurrences(of: #"(?i)<li[^>]*>"#, with: "• ", options: .regularExpression)
            raw = raw.replacingOccurrences(of: #"<[^>]+>"#, with: "", options: .regularExpression)
            let lines = decodeEntities(raw)
                .components(separatedBy: .newlines)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            description = lines.joined(separator: "\n\n")
        }

        if description.isEmpty {
            description = "Open the full job posting on HerJobs to review complete responsibilities and submit your application."
        }

        return JobDetailInfo(overviewPairs: pairs, descriptionText: description)
    }

    private nonisolated static func extractLabeledValue(_ label: String, in html: String) -> String? {
        let escaped = NSRegularExpression.escapedPattern(for: label)
        let pattern = "<span class=\"title\">\\s*\(escaped)\\s*</span>([\\s\\S]*?)</(?:p|li)>"
        return firstMatch(pattern, in: html).map { cleanText($0[1]) }
    }

    private nonisolated static func splitTitleAndCount(_ text: String) -> (String, Int) {
        if let m = firstMatch(#"^(.*?)\((\d+)\)\s*$"#, in: text) {
            return (m[1].trimmingCharacters(in: .whitespacesAndNewlines), Int(m[2]) ?? 0)
        }
        return (text, 0)
    }

    private nonisolated static func cleanText(_ html: String) -> String {
        let stripped = html.replacingOccurrences(of: #"<[^>]+>"#, with: " ", options: .regularExpression)
        return decodeEntities(stripped)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private nonisolated static func decodeEntities(_ str: String) -> String {
        str
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&rsquo;", with: "'")
            .replacingOccurrences(of: "&lsquo;", with: "'")
            .replacingOccurrences(of: "&ndash;", with: "–")
            .replacingOccurrences(of: "&mdash;", with: "—")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
    }

    private nonisolated static func firstMatch(_ pattern: String, in text: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return nil }
        let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, options: [], range: nsRange) else { return nil }
        return (0..<match.numberOfRanges).map { idx in
            guard let r = Range(match.range(at: idx), in: text) else { return "" }
            return String(text[r])
        }
    }

    private nonisolated static func allMatches(_ pattern: String, in text: String) -> [[String]] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return [] }
        let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.matches(in: text, options: [], range: nsRange).map { match in
            (0..<match.numberOfRanges).map { idx in
                guard let r = Range(match.range(at: idx), in: text) else { return "" }
                return String(text[r])
            }
        }
    }
}
