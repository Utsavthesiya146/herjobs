import SwiftUI

private enum HerTheme {
    static let pink = Color(red: 237 / 255, green: 45 / 255, blue: 123 / 255)
    static let plum = Color(red: 138 / 255, green: 21 / 255, blue: 86 / 255)
    static let softPink = Color(red: 1.0, green: 0.94, blue: 0.97)
    static let ink = Color(red: 15 / 255, green: 23 / 255, blue: 42 / 255)
    static let muted = Color(red: 100 / 255, green: 116 / 255, blue: 139 / 255)
    static let cardBorder = Color(red: 243 / 255, green: 224 / 255, blue: 234 / 255)
}

struct HerJobsRootTabView: View {
    @StateObject private var store = HerJobsDataStore()
    @State private var selectedTab = 0
    @State private var portalDestination: PortalDestination?

    var body: some View {
        TabView(selection: $selectedTab) {
            DiscoverHomeView(store: store, selectedTab: $selectedTab) { dest in
                portalDestination = dest
            }
            .tabItem {
                Label("Discover", systemImage: "sparkles")
            }
            .tag(0)

            JobsDirectoryView(store: store) { dest in
                portalDestination = dest
            }
            .tabItem {
                Label("Jobs", systemImage: "briefcase.fill")
            }
            .tag(1)

            CategoriesDirectoryView(store: store) { dest in
                portalDestination = dest
            }
            .tabItem {
                Label("Categories", systemImage: "square.grid.2x2.fill")
            }
            .tag(2)

            CareerToolkitView(store: store) { dest in
                portalDestination = dest
            }
            .tabItem {
                Label("Resume", systemImage: "doc.richtext.fill")
            }
            .tag(3)

            AccountHubView(store: store, selectedTab: $selectedTab) { dest in
                portalDestination = dest
            }
            .tabItem {
                Label("Account", systemImage: "person.crop.circle.fill")
            }
            .tag(4)
        }
        .accentColor(HerTheme.pink)
        .sheet(item: $portalDestination) { dest in
            HerJobsPortalSheet(destination: dest)
        }
        .task {
            await store.loadInitialDataIfNeeded()
        }
    }
}

// MARK: - Tab 1: Discover Home (Native)

private struct DiscoverHomeView: View {
    @ObservedObject var store: HerJobsDataStore
    @Binding var selectedTab: Int
    let openPortal: (PortalDestination) -> Void

    @State private var quickFilter = "All"
    private let filters = ["All", "Full Time", "Part Time", "Work From Home", "Remote", "Fresher"]

    private var filteredFeatured: [JobListing] {
        guard quickFilter != "All" else { return store.featuredJobs }
        let q = quickFilter.lowercased()
        let matches = store.directoryJobs.filter { job in
            job.title.lowercased().contains(q) ||
            job.jobType.lowercased().contains(q) ||
            job.location.lowercased().contains(q) ||
            job.experience.lowercased().contains(q) ||
            job.category.lowercased().contains(q)
        }
        return matches.isEmpty ? store.featuredJobs : matches
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heroHeader

                    statsStrip

                    quickActionsRow

                    filterChipStrip

                    HStack {
                        Text(quickFilter == "All" ? "Featured Opportunities" : "\(quickFilter) Roles")
                            .font(.title3.bold())
                            .foregroundColor(HerTheme.ink)
                        Spacer()
                        Button("See All") {
                            selectedTab = 1
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(HerTheme.pink)
                    }
                    .padding(.horizontal)

                    if store.isLoadingJobs && store.featuredJobs.isEmpty {
                        ProgressView("Syncing live jobs from HerJobs...")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                    } else if filteredFeatured.isEmpty {
                        emptyJobsCard
                    } else {
                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 320, maximum: 560), spacing: 14)],
                            spacing: 14
                        ) {
                            ForEach(filteredFeatured) { job in
                                NavigationLink(destination: JobDetailView(job: job, store: store, openPortal: openPortal)) {
                                    JobListingCardView(job: job, store: store)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical, 14)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("HerJobs")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        openPortal(PortalDestination(title: "Sign In", url: URL(string: "https://herjobs.in/login")!))
                    }) {
                        Label("Sign In", systemImage: "person.badge.key")
                            .font(.system(size: 15, weight: .semibold))
                    }
                }
            }
            .refreshable {
                await store.refreshAllJobs()
            }
        }
        .navigationViewStyle(.stack)
    }

    private var heroHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image("LaunchLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 2) {
                    Text("HerJobs Career Hub")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                    Text("Verified remote, flexible & full-time roles for women")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.9))
                }
                Spacer()
            }

            HStack(spacing: 10) {
                Button(action: { selectedTab = 1 }) {
                    Label("Search Jobs", systemImage: "magnifyingglass")
                        .font(.system(size: 15, weight: .semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Color.white)
                        .foregroundColor(HerTheme.pink)
                        .clipShape(Capsule())
                }

                Button(action: { selectedTab = 3 }) {
                    Label("PDF Resume", systemImage: "doc.badge.plus")
                        .font(.system(size: 15, weight: .semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Color.white.opacity(0.2))
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [HerTheme.pink, HerTheme.plum],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: HerTheme.pink.opacity(0.25), radius: 10, x: 0, y: 5)
        .padding(.horizontal)
    }

    private var statsStrip: some View {
        HStack(spacing: 10) {
            StatPillView(title: "Live Roles", value: "\(max(store.directoryJobs.count, store.featuredJobs.count))", icon: "briefcase.fill")
            StatPillView(title: "Saved", value: "\(store.savedJobs.count)", icon: "bookmark.fill")
            StatPillView(title: "Tracked", value: "\(store.trackedApplications.count)", icon: "checkmark.circle.fill")
            StatPillView(title: "Resume", value: "\(store.resumeDraft.completionScore)%", icon: "doc.text.fill")
        }
        .padding(.horizontal)
    }

    private var quickActionsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                QuickActionTile(title: "Resume PDF", subtitle: "Build & Export", icon: "doc.richtext.fill") {
                    selectedTab = 3
                }
                QuickActionTile(title: "Explore Sectors", subtitle: "\(store.categories.count) Categories", icon: "square.grid.2x2.fill") {
                    selectedTab = 2
                }
                QuickActionTile(title: "Candidate Sign Up", subtitle: "Create Account", icon: "person.badge.plus") {
                    openPortal(PortalDestination(title: "Create Account", url: URL(string: "https://herjobs.in/register")!))
                }
                QuickActionTile(title: "Employer Portal", subtitle: "Post Free Job", icon: "building.2.fill") {
                    openPortal(PortalDestination(title: "Employer Sign In", url: URL(string: "https://herjobs.in/recruiter_login")!))
                }
            }
            .padding(.horizontal)
        }
    }

    private var filterChipStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filters, id: \.self) { chip in
                    Button(action: { quickFilter = chip }) {
                        Text(chip)
                            .font(.system(size: 15, weight: .medium))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(quickFilter == chip ? HerTheme.pink : Color(.secondarySystemGroupedBackground))
                            .foregroundColor(quickFilter == chip ? .white : HerTheme.ink)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(quickFilter == chip ? Color.clear : HerTheme.cardBorder, lineWidth: 1)
                            )
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var emptyJobsCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.largeTitle)
                .foregroundColor(HerTheme.pink)
            Text(store.lastErrorMessage ?? "No matching roles right now.")
                .font(.subheadline)
                .foregroundColor(HerTheme.muted)
                .multilineTextAlignment(.center)
            Button("Refresh Jobs") {
                Task { await store.refreshAllJobs() }
            }
            .buttonStyle(.borderedProminent)
            .tint(HerTheme.pink)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
}

private struct StatPillView: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(HerTheme.pink)
            Text(value)
                .font(.headline.bold())
                .foregroundColor(HerTheme.ink)
            Text(title)
                .font(.caption2)
                .foregroundColor(HerTheme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct QuickActionTile: View {
    let title: String
    let subtitle: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(HerTheme.pink)
                    .frame(width: 36, height: 36)
                    .background(HerTheme.softPink)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(HerTheme.ink)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(HerTheme.muted)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(HerTheme.cardBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tab 2: Live Jobs Directory & Saved Offline Bookmarks

private struct JobsDirectoryView: View {
    @ObservedObject var store: HerJobsDataStore
    let openPortal: (PortalDestination) -> Void

    @State private var segment = 0
    @State private var searchText = ""
    @State private var liveSearchResults: [JobListing]?
    @State private var isSearchingServer = false

    private var displayedJobs: [JobListing] {
        let base = segment == 1 ? store.savedJobs : (liveSearchResults ?? store.directoryJobs)
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return base }
        if segment == 0 && liveSearchResults != nil {
            return base
        }
        return base.filter {
            $0.title.lowercased().contains(q) ||
            $0.category.lowercased().contains(q) ||
            $0.location.lowercased().contains(q) ||
            $0.jobType.lowercased().contains(q) ||
            $0.salary.lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Picker("Jobs Mode", selection: $segment) {
                    Text("Live Jobs (\(store.directoryJobs.count))").tag(0)
                    Text("Saved (\(store.savedJobs.count))").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color(.systemGroupedBackground))

                ScrollView {
                    if segment == 0 && !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        HStack {
                            Button(action: runServerSearch) {
                                Label(
                                    isSearchingServer ? "Searching HerJobs..." : "Search All Live Jobs for \"\(searchText)\"",
                                    systemImage: "magnifyingglass.circle.fill"
                                )
                                .font(.system(size: 15, weight: .semibold))
                            }
                            .disabled(isSearchingServer)
                            Spacer()
                            if liveSearchResults != nil {
                                Button("Reset") {
                                    liveSearchResults = nil
                                    searchText = ""
                                }
                                .font(.system(size: 12, weight: .semibold))
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                    }

                    if displayedJobs.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: segment == 1 ? "bookmark.slash" : "briefcase")
                                .font(.largeTitle)
                                .foregroundColor(HerTheme.pink)
                            Text(segment == 1 ? "No saved jobs yet. Tap the bookmark icon on any job to save it for offline reading." : "No matching jobs found.")
                                .font(.subheadline)
                                .foregroundColor(HerTheme.muted)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else {
                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 320, maximum: 560), spacing: 14)],
                            spacing: 14
                        ) {
                            ForEach(displayedJobs) { job in
                                NavigationLink(destination: JobDetailView(job: job, store: store, openPortal: openPortal)) {
                                    JobListingCardView(job: job, store: store)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()

                        if segment == 0 && liveSearchResults == nil && searchText.isEmpty && store.canLoadMoreJobs {
                            Button(action: {
                                Task { await store.loadMoreJobs() }
                            }) {
                                if store.isLoadingMoreJobs {
                                    ProgressView()
                                        .padding(.vertical, 8)
                                } else {
                                    Text("Load More Opportunities")
                                        .font(.system(size: 15, weight: .semibold))
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                }
                            }
                            .buttonStyle(.bordered)
                            .tint(HerTheme.pink)
                            .padding(.bottom, 24)
                        }
                    }
                }
                .background(Color(.systemGroupedBackground))
                .refreshable {
                    liveSearchResults = nil
                    await store.refreshAllJobs()
                }
            }
            .navigationTitle("Jobs")
            .searchable(text: $searchText, prompt: "Role, skill, city (e.g. Teacher, HR, Bengaluru)")
            .onSubmit(of: .search) {
                if segment == 0 {
                    runServerSearch()
                }
            }
            .onChange(of: searchText) { newValue in
                if newValue.isEmpty {
                    liveSearchResults = nil
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func runServerSearch() {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        isSearchingServer = true
        Task {
            let results = await store.searchLiveJobs(query: q)
            liveSearchResults = results
            isSearchingServer = false
        }
    }
}

// MARK: - Job Card Component

private struct JobListingCardView: View {
    let job: JobListing
    @ObservedObject var store: HerJobsDataStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(HerTheme.softPink)
                        .frame(width: 44, height: 44)
                    Image(systemName: "briefcase.fill")
                        .foregroundColor(HerTheme.pink)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(job.title)
                        .font(.headline)
                        .foregroundColor(HerTheme.ink)
                        .lineLimit(2)
                    Text(job.category)
                        .font(.caption)
                        .foregroundColor(HerTheme.muted)
                        .lineLimit(1)
                }

                Spacer()

                Button(action: { store.toggleSave(job) }) {
                    Image(systemName: store.isSaved(job) ? "bookmark.fill" : "bookmark")
                        .font(.title3)
                        .foregroundColor(store.isSaved(job) ? HerTheme.pink : HerTheme.muted)
                        .padding(6)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                JobTagChip(icon: "mappin.and.ellipse", text: job.location)
                JobTagChip(icon: "indianrupeesign.circle", text: job.salary)
            }

            HStack(spacing: 8) {
                JobTagChip(icon: "clock", text: job.jobType)
                JobTagChip(icon: "person.2", text: "Exp: \(job.experience)")
                Spacer()
                if let stage = store.trackedStage(for: job) {
                    Text(stage.rawValue)
                        .font(.system(size: 11, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(HerTheme.pink.opacity(0.14))
                        .foregroundColor(HerTheme.pink)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(HerTheme.cardBorder, lineWidth: 1)
        )
    }
}

private struct JobTagChip: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(HerTheme.pink)
            Text(text)
                .font(.caption)
                .foregroundColor(HerTheme.ink)
                .lineLimit(1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(.tertiarySystemGroupedBackground))
        .clipShape(Capsule())
    }
}

// MARK: - Native Job Detail View

private struct JobDetailView: View {
    let job: JobListing
    @ObservedObject var store: HerJobsDataStore
    let openPortal: (PortalDestination) -> Void

    @State private var detail: JobDetailInfo?
    @State private var isLoading = true
    @State private var shareItem: ShareSheetItem?
    @State private var showReminderSheet = false
    @State private var reminderDate = Date().addingTimeInterval(86400)
    @State private var alertMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerCard

                trackerActionCard

                if isLoading {
                    ProgressView("Loading full job details...")
                        .frame(maxWidth: .infinity)
                        .padding()
                } else if let detail = detail {
                    if !detail.overviewPairs.isEmpty {
                        overviewGrid(pairs: detail.overviewPairs)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Job Description")
                            .font(.headline)
                            .foregroundColor(HerTheme.ink)
                        Text(detail.descriptionText)
                            .font(.body)
                            .foregroundColor(.primary)
                            .lineSpacing(4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Button(action: applyNow) {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text("Apply on HerJobs")
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(HerTheme.pink)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Job Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button(action: { store.toggleSave(job) }) {
                    Image(systemName: store.isSaved(job) ? "bookmark.fill" : "bookmark")
                }
                Button(action: {
                    if let url = URL(string: job.detailUrl) {
                        shareItem = ShareSheetItem(items: ["Check out this job on HerJobs: \(job.title)", url])
                    }
                }) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .sheet(item: $shareItem) { item in
            ActivityShareSheet(items: item.items)
        }
        .sheet(isPresented: $showReminderSheet) {
            NavigationView {
                Form {
                    DatePicker("Interview Date & Time", selection: $reminderDate, in: Date()...)
                    Section {
                        Button("Schedule Notification") {
                            store.upsertTrackedApplication(job: job, stage: .interview, interviewDate: reminderDate)
                            store.scheduleInterviewReminder(for: job, at: reminderDate) { _, message in
                                showReminderSheet = false
                                alertMessage = message
                            }
                        }
                        .foregroundColor(HerTheme.pink)
                    }
                }
                .navigationTitle("Interview Reminder")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showReminderSheet = false }
                    }
                }
            }
            .navigationViewStyle(.stack)
        }
        .alert("HerJobs", isPresented: Binding(get: { alertMessage != nil }, set: { if !$0 { alertMessage = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage ?? "")
        }
        .task {
            detail = await store.fetchJobDetail(for: job)
            isLoading = false
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(job.title)
                .font(.title2.bold())
                .foregroundColor(HerTheme.ink)
            Text(job.category)
                .font(.subheadline)
                .foregroundColor(HerTheme.pink)

            Divider()

            HStack(spacing: 12) {
                Label(job.location, systemImage: "mappin.and.ellipse")
                Spacer()
                Label(job.postedAgo, systemImage: "clock")
            }
            .font(.caption)
            .foregroundColor(HerTheme.muted)

            HStack(spacing: 12) {
                Label(job.salary, systemImage: "indianrupeesign.circle.fill")
                Spacer()
                Label("\(job.vacancies) Opening(s)", systemImage: "person.3.fill")
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundColor(HerTheme.ink)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var trackerActionCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Application Status Tracker")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(HerTheme.ink)
                Spacer()
                Button(action: { showReminderSheet = true }) {
                    Label("Interview Alert", systemImage: "bell.badge.fill")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(HerTheme.pink)
            }

            HStack(spacing: 8) {
                ForEach(ApplicationStage.allCases) { stage in
                    let active = store.trackedStage(for: job) == stage
                    Button(action: {
                        store.upsertTrackedApplication(job: job, stage: stage)
                    }) {
                        Text(stage.rawValue)
                            .font(.system(size: 12, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(active ? HerTheme.pink : Color(.tertiarySystemGroupedBackground))
                            .foregroundColor(active ? .white : HerTheme.ink)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func overviewGrid(pairs: [(label: String, value: String)]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 10)], spacing: 10) {
            ForEach(Array(pairs.prefix(8).enumerated()), id: \.offset) { _, pair in
                VStack(alignment: .leading, spacing: 4) {
                    Text(pair.label)
                        .font(.caption)
                        .foregroundColor(HerTheme.muted)
                    Text(pair.value)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(HerTheme.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func applyNow() {
        if store.trackedStage(for: job) == nil {
            store.upsertTrackedApplication(job: job, stage: .applied)
        }
        if let url = URL(string: job.detailUrl) {
            openPortal(PortalDestination(title: job.title, url: url))
        }
    }
}

// MARK: - Tab 3: Categories Directory (Native)

private struct CategoriesDirectoryView: View {
    @ObservedObject var store: HerJobsDataStore
    let openPortal: (PortalDestination) -> Void

    @State private var searchText = ""
    @State private var showActiveOnly = true

    private var filteredCategories: [JobCategoryItem] {
        var list = store.categories
        if showActiveOnly {
            let active = list.filter { $0.count > 0 }
            if !active.isEmpty { list = active }
        }
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return list }
        return list.filter {
            $0.name.lowercased().contains(q) ||
            $0.subcategories.contains(where: { $0.name.lowercased().contains(q) })
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Picker("Category Filter", selection: $showActiveOnly) {
                    Text("With Active Jobs").tag(true)
                    Text("All Sectors (\(store.categories.count))").tag(false)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color(.systemGroupedBackground))

                ScrollView {
                    if store.isLoadingCategories && store.categories.isEmpty {
                        ProgressView("Loading sectors...")
                            .padding(.vertical, 48)
                    } else {
                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 280, maximum: 520), spacing: 12)],
                            spacing: 12
                        ) {
                            ForEach(filteredCategories) { cat in
                                NavigationLink(destination: CategoryJobsView(category: cat, store: store, openPortal: openPortal)) {
                                    CategoryCardView(category: cat)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
                .background(Color(.systemGroupedBackground))
                .refreshable {
                    await store.refreshCategories()
                }
            }
            .navigationTitle("Job Categories")
            .searchable(text: $searchText, prompt: "Search sectors (e.g. HR, Teaching, IT)")
        }
        .navigationViewStyle(.stack)
    }
}

private struct CategoryCardView: View {
    let category: JobCategoryItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "folder.fill.badge.person.crop")
                    .font(.title3)
                    .foregroundColor(HerTheme.pink)
                    .frame(width: 38, height: 38)
                    .background(HerTheme.softPink)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 2) {
                    Text(category.name)
                        .font(.headline)
                        .foregroundColor(HerTheme.ink)
                        .lineLimit(2)
                    Text("\(category.subcategories.count) specializations")
                        .font(.caption)
                        .foregroundColor(HerTheme.muted)
                }
                Spacer()
                Text("\(category.count)")
                    .font(.subheadline.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(category.count > 0 ? HerTheme.pink : Color(.tertiarySystemGroupedBackground))
                    .foregroundColor(category.count > 0 ? .white : HerTheme.muted)
                    .clipShape(Capsule())
            }

            if !category.subcategories.isEmpty {
                Text(category.subcategories.prefix(3).map(\.name).joined(separator: " â€¢ "))
                    .font(.caption)
                    .foregroundColor(HerTheme.muted)
                    .lineLimit(1)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(HerTheme.cardBorder, lineWidth: 1))
    }
}

private struct CategoryJobsView: View {
    let category: JobCategoryItem
    @ObservedObject var store: HerJobsDataStore
    let openPortal: (PortalDestination) -> Void

    @State private var jobs: [JobListing] = []
    @State private var isLoading = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if !category.subcategories.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(category.subcategories) { sub in
                                Text("\(sub.name) (\(sub.count))")
                                    .font(.system(size: 12, weight: .medium))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(HerTheme.softPink)
                                    .foregroundColor(HerTheme.ink)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                if isLoading {
                    ProgressView("Loading \(category.name) roles...")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                } else if jobs.isEmpty {
                    VStack(spacing: 12) {
                        Text("No open listings cached in this sector right now.")
                            .font(.subheadline)
                            .foregroundColor(HerTheme.muted)
                        if let url = URL(string: category.url) {
                            Button("Open Sector on HerJobs") {
                                openPortal(PortalDestination(title: category.name, url: url))
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(HerTheme.pink)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320, maximum: 560), spacing: 14)], spacing: 14) {
                        ForEach(jobs) { job in
                            NavigationLink(destination: JobDetailView(job: job, store: store, openPortal: openPortal)) {
                                JobListingCardView(job: job, store: store)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            jobs = await store.fetchJobsForCategory(catCode: category.id, categoryName: category.name)
            isLoading = false
        }
    }
}

// MARK: - Tab 4: Career Toolkit (Native PDF Resume Builder + Application Tracker)

private struct CareerToolkitView: View {
    @ObservedObject var store: HerJobsDataStore
    let openPortal: (PortalDestination) -> Void

    @State private var segment = 0
    @State private var newSkill = ""
    @State private var showAddExperience = false
    @State private var showAddEducation = false
    @State private var pdfSheetItem: ResumePDFSheetItem?
    @State private var showSavedToast = false

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Picker("Toolkit Mode", selection: $segment) {
                    Text("Resume PDF Builder").tag(0)
                    Text("App Tracker (\(store.trackedApplications.count))").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color(.systemGroupedBackground))

                if segment == 0 {
                    resumeBuilderForm
                } else {
                    trackerListView
                }
            }
            .navigationTitle("Career Toolkit")
            .sheet(item: $pdfSheetItem) { item in
                ResumePDFPreviewSheet(fileURL: item.url)
            }
            .sheet(isPresented: $showAddExperience) {
                AddExperienceSheet { item in
                    store.resumeDraft.experiences.append(item)
                    store.saveResumeDraft()
                }
            }
            .sheet(isPresented: $showAddEducation) {
                AddEducationSheet { item in
                    store.resumeDraft.education.append(item)
                    store.saveResumeDraft()
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private var resumeBuilderForm: some View {
        Form {
            Section {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("On-Device PDF Resume Studio")
                            .font(.headline)
                        Text("Completion: \(store.resumeDraft.completionScore)% â€¢ Ready to export PDF")
                            .font(.caption)
                            .foregroundColor(HerTheme.muted)
                    }
                    Spacer()
                    Button(action: exportPDF) {
                        Label("Preview PDF", systemImage: "doc.viewfinder.fill")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(HerTheme.pink)
                }
            }

            Section(header: Text("Personal Profile")) {
                TextField("Full Name", text: $store.resumeDraft.fullName)
                TextField("Target Job Title (e.g. HR Executive)", text: $store.resumeDraft.headline)
                TextField("Email Address", text: $store.resumeDraft.email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                TextField("Phone Number (Optional)", text: $store.resumeDraft.phone)
                    .keyboardType(.phonePad)
                TextField("City / Location", text: $store.resumeDraft.location)
            }

            Section(header: Text("Career Summary")) {
                TextEditor(text: $store.resumeDraft.summary)
                    .frame(minHeight: 80)
            }

            Section(header: Text("Skills")) {
                HStack {
                    TextField("Add a skill (e.g. Excel, Communication)", text: $newSkill)
                    Button("Add") {
                        let cleaned = newSkill.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !cleaned.isEmpty else { return }
                        store.resumeDraft.skills.append(cleaned)
                        newSkill = ""
                        store.saveResumeDraft()
                    }
                    .foregroundColor(HerTheme.pink)
                }

                ForEach(store.resumeDraft.skills, id: \.self) { skill in
                    Text(skill)
                }
                .onDelete { offsets in
                    store.resumeDraft.skills.remove(atOffsets: offsets)
                    store.saveResumeDraft()
                }
            }

            Section(header: Text("Work Experience")) {
                ForEach(store.resumeDraft.experiences) { exp in
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(exp.role) â€” \(exp.company)")
                            .font(.system(size: 15, weight: .semibold))
                        if !exp.duration.isEmpty {
                            Text(exp.duration)
                                .font(.caption)
                                .foregroundColor(HerTheme.muted)
                        }
                    }
                }
                .onDelete { offsets in
                    store.resumeDraft.experiences.remove(atOffsets: offsets)
                    store.saveResumeDraft()
                }

                Button(action: { showAddExperience = true }) {
                    Label("Add Work Experience", systemImage: "plus.circle.fill")
                        .foregroundColor(HerTheme.pink)
                }
            }

            Section(header: Text("Education")) {
                ForEach(store.resumeDraft.education) { edu in
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(edu.degree) â€” \(edu.institution)")
                            .font(.system(size: 15, weight: .semibold))
                        if !edu.year.isEmpty {
                            Text(edu.year)
                                .font(.caption)
                                .foregroundColor(HerTheme.muted)
                        }
                    }
                }
                .onDelete { offsets in
                    store.resumeDraft.education.remove(atOffsets: offsets)
                    store.saveResumeDraft()
                }

                Button(action: { showAddEducation = true }) {
                    Label("Add Education", systemImage: "plus.circle.fill")
                        .foregroundColor(HerTheme.pink)
                }
            }

            Section {
                Button(action: {
                    store.saveResumeDraft()
                    showSavedToast = true
                }) {
                    HStack {
                        Spacer()
                        Label(showSavedToast ? "Draft Saved On Device" : "Save Resume Draft", systemImage: "checkmark.circle.fill")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                    }
                }
                .foregroundColor(HerTheme.pink)

                Button(action: {
                    openPortal(PortalDestination(title: "Online Resume Sync", url: URL(string: "https://herjobs.in/user/resume")!))
                }) {
                    HStack {
                        Spacer()
                        Label("Upload / Sync with HerJobs Profile", systemImage: "icloud.and.arrow.up")
                        Spacer()
                    }
                }
            }
        }
        .onChange(of: store.resumeDraft.fullName) { _ in store.saveResumeDraft() }
        .onChange(of: store.resumeDraft.headline) { _ in store.saveResumeDraft() }
        .onChange(of: store.resumeDraft.email) { _ in store.saveResumeDraft() }
        .onChange(of: store.resumeDraft.phone) { _ in store.saveResumeDraft() }
        .onChange(of: store.resumeDraft.location) { _ in store.saveResumeDraft() }
        .onChange(of: store.resumeDraft.summary) { _ in store.saveResumeDraft() }
    }

    private var trackerListView: some View {
        List {
            if store.trackedApplications.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checklist")
                        .font(.largeTitle)
                        .foregroundColor(HerTheme.pink)
                    Text("Track your job applications here. Open any job and choose Interested, Applied, Interview, or Offer.")
                        .font(.subheadline)
                        .foregroundColor(HerTheme.muted)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                ForEach(store.trackedApplications) { item in
                    NavigationLink(destination: JobDetailView(job: item.job, store: store, openPortal: openPortal)) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.job.title)
                                    .font(.headline)
                                Text(item.job.location)
                                    .font(.caption)
                                    .foregroundColor(HerTheme.muted)
                                if let interviewDate = item.interviewDate {
                                    Label(
                                        DateFormatter.localizedString(from: interviewDate, dateStyle: .medium, timeStyle: .short),
                                        systemImage: "bell.fill"
                                    )
                                    .font(.caption2)
                                    .foregroundColor(HerTheme.pink)
                                }
                            }
                            Spacer()
                            Label(item.stage.rawValue, systemImage: item.stage.systemImage)
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(HerTheme.softPink)
                                .foregroundColor(HerTheme.pink)
                                .clipShape(Capsule())
                        }
                    }
                }
                .onDelete { offsets in
                    for idx in offsets {
                        let id = store.trackedApplications[idx].id
                        store.removeTrackedApplication(id: id)
                    }
                }
            }
        }
    }

    private func exportPDF() {
        store.saveResumeDraft()
        if let url = store.generateResumePDF() {
            pdfSheetItem = ResumePDFSheetItem(url: url)
        }
    }
}

private struct AddExperienceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var role = ""
    @State private var company = ""
    @State private var duration = ""
    @State private var details = ""
    let onSave: (ResumeExperienceItem) -> Void

    var body: some View {
        NavigationView {
            Form {
                TextField("Role / Position", text: $role)
                TextField("Company Name", text: $company)
                TextField("Duration (e.g. 2022 - 2025)", text: $duration)
                Section(header: Text("Key Responsibilities")) {
                    TextEditor(text: $details).frame(minHeight: 80)
                }
            }
            .navigationTitle("Add Experience")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(ResumeExperienceItem(role: role, company: company, duration: duration, details: details))
                        dismiss()
                    }
                    .disabled(role.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

private struct AddEducationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var degree = ""
    @State private var institution = ""
    @State private var year = ""
    let onSave: (ResumeEducationItem) -> Void

    var body: some View {
        NavigationView {
            Form {
                TextField("Degree / Qualification", text: $degree)
                TextField("School / University", text: $institution)
                TextField("Passing Year (e.g. 2023)", text: $year)
            }
            .navigationTitle("Add Education")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(ResumeEducationItem(degree: degree, institution: institution, year: year))
                        dismiss()
                    }
                    .disabled(degree.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Tab 5: Account Hub (Native + Direct Account Deletion & Portal Auth)

private struct AccountHubView: View {
    @ObservedObject var store: HerJobsDataStore
    @Binding var selectedTab: Int
    let openPortal: (PortalDestination) -> Void

    @State private var showCacheClearedAlert = false

    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack(spacing: 14) {
                        Image("LaunchLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 52, height: 52)
                            .background(HerTheme.softPink)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        VStack(alignment: .leading, spacing: 3) {
                            Text("HerJobs Account")
                                .font(.headline)
                            Text("Sync applications, manage profile, or create a free job seeker account.")
                                .font(.caption)
                                .foregroundColor(HerTheme.muted)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section(header: Text("HerJobs Portal")) {
                    Button(action: {
                        openPortal(PortalDestination(title: "Candidate Sign In", url: URL(string: "https://herjobs.in/login")!))
                    }) {
                        Label("Sign In (Job Seeker)", systemImage: "person.badge.key.fill")
                    }

                    Button(action: {
                        openPortal(PortalDestination(title: "Create Account", url: URL(string: "https://herjobs.in/register")!))
                    }) {
                        Label("Create Free Account (Sign Up)", systemImage: "person.badge.plus")
                    }

                    Button(action: {
                        openPortal(PortalDestination(title: "Candidate Dashboard", url: URL(string: "https://herjobs.in/user/dashboard")!))
                    }) {
                        Label("My Dashboard & Applied Jobs", systemImage: "rectangle.grid.1x2.fill")
                    }

                    Button(action: {
                        openPortal(PortalDestination(title: "Employer Sign In", url: URL(string: "https://herjobs.in/recruiter_login")!))
                    }) {
                        Label("Employer / Recruiter Sign In", systemImage: "building.2.fill")
                    }
                }

                Section(header: Text("Account Management")) {
                    Button(role: .destructive, action: {
                        openPortal(PortalDestination(title: "Delete Account", url: URL(string: "https://herjobs.in/user/profile/delete_account")!))
                    }) {
                        Label("Delete Candidate Account", systemImage: "trash.fill")
                    }

                    Button(role: .destructive, action: {
                        openPortal(PortalDestination(title: "Delete Company Account", url: URL(string: "https://herjobs.in/company/profile/delete_account")!))
                    }) {
                        Label("Delete Employer Account", systemImage: "trash")
                    }
                }

                Section(header: Text("On-Device Data")) {
                    Button(action: { selectedTab = 1 }) {
                        HStack {
                            Label("Saved Jobs", systemImage: "bookmark.fill")
                            Spacer()
                            Text("\(store.savedJobs.count)").foregroundColor(HerTheme.muted)
                        }
                    }

                    Button(action: { selectedTab = 3 }) {
                        HStack {
                            Label("Tracked Applications", systemImage: "checklist")
                            Spacer()
                            Text("\(store.trackedApplications.count)").foregroundColor(HerTheme.muted)
                        }
                    }

                    Button(action: {
                        store.clearLocalCache()
                        showCacheClearedAlert = true
                    }) {
                        Label("Refresh Cached Job Data", systemImage: "arrow.triangle.2.circlepath")
                    }
                }

                Section(header: Text("Legal & Info")) {
                    Button(action: {
                        openPortal(PortalDestination(title: "Privacy Policy", url: URL(string: "https://herjobs.in/privacy_policy")!))
                    }) {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                    }

                    Button(action: {
                        openPortal(PortalDestination(title: "Terms & Conditions", url: URL(string: "https://herjobs.in/terms_and_conditions")!))
                    }) {
                        Label("Terms & Conditions", systemImage: "doc.plaintext.fill")
                    }

                    HStack {
                        Label("Version", systemImage: "info.circle")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
                            .foregroundColor(HerTheme.muted)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Account")
            .alert("Cache Cleared", isPresented: $showCacheClearedAlert) {
                Button("OK", role: .cancel) {
                    Task { await store.refreshAllJobs() }
                }
            } message: {
                Text("Refreshing live job listings and categories from HerJobs.")
            }
        }
        .navigationViewStyle(.stack)
    }
}

