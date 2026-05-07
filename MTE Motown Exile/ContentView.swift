//
//  ContentView.swift
//  MTE: Motown Exile
//
//  Created by Ryan Relken on 4/11/26.
//

import SwiftUI
import CloudKit
import MapKit
import WebKit

struct ContentView: View {
    @Environment(\.openURL) private var openURL
    @State private var browserModel = BrowserViewModel(homeURL: URL(string: "https://motownexile.com")!)
    @State private var watchModel = BrowserViewModel(homeURL: URL(string: "https://www.youtube.com/@motownexile")!)
    @State private var bookmarkStore = BookmarkStore()
    @State private var isShowingBookmarks = false
    @State private var fanMapStore = FanPinStore()
    @State private var pendingFanCoordinate: CLLocationCoordinate2D?
    @State private var selectedFanPin: FanPin?
    @State private var reportingFanPin: FanPin?
    @State private var isShowingCommunityGuidelines = false
    @State private var isShowingSupport = false

    var body: some View {
        TabView {
            browserTab
                .tabItem {
                    Label("Read", systemImage: "newspaper")
                }

            watchTab
                .tabItem {
                    Label("Watch", systemImage: "play.rectangle")
                }

            fansMapTab
                .tabItem {
                    Label("Fans in Exile", systemImage: "map")
                }
        }
    }

    private var browserTab: some View {
        NavigationStack {
            ZStack {
                BrowserWebView(browserModel: browserModel)
                    .ignoresSafeArea(edges: .bottom)

                if browserModel.isLoading {
                    ProgressView("Loading Motown Exile")
                        .padding(20)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .accessibilityIdentifier("browser.loading")
                }

                if let loadError = browserModel.loadError {
                    ContentUnavailableView {
                        Label("Can't Load Motown Exile", systemImage: "wifi.slash")
                    } description: {
                        Text(loadError)
                    } actions: {
                        Button("Try Again") {
                            browserModel.reload()
                        }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("browser.retry")

                        Button("Open in Safari") {
                            openURL(browserModel.currentURL ?? browserModel.homeURL)
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                    .background(.regularMaterial)
                }
            }
            .navigationTitle("Motown Exile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingBookmarks = true
                    } label: {
                        Label("Bookmarks", systemImage: "book.closed")
                    }
                    .accessibilityIdentifier("browser.bookmarks")
                }

                ToolbarItemGroup(placement: .bottomBar) {
                    Button {
                        browserModel.loadHome()
                    } label: {
                        Label("Home", systemImage: "house")
                    }
                    .accessibilityIdentifier("browser.home")

                    Button {
                        browserModel.goBack()
                    } label: {
                        Label("Back", systemImage: "chevron.backward")
                    }
                    .disabled(!browserModel.canGoBack)
                    .accessibilityIdentifier("browser.back")

                    Button {
                        browserModel.goForward()
                    } label: {
                        Label("Forward", systemImage: "chevron.forward")
                    }
                    .disabled(!browserModel.canGoForward)
                    .accessibilityIdentifier("browser.forward")

                    Button {
                        browserModel.reload()
                    } label: {
                        Label("Reload", systemImage: "arrow.clockwise")
                    }
                    .accessibilityIdentifier("browser.reload")

                    Spacer()

                    Button {
                        bookmarkStore.toggleBookmark(
                            url: browserModel.currentURL ?? browserModel.homeURL,
                            title: browserModel.pageTitle ?? "Motown Exile"
                        )
                    } label: {
                        Label(
                            bookmarkStore.contains(url: browserModel.currentURL ?? browserModel.homeURL) ? "Remove Bookmark" : "Save Bookmark",
                            systemImage: bookmarkStore.contains(url: browserModel.currentURL ?? browserModel.homeURL) ? "bookmark.fill" : "bookmark"
                        )
                    }
                    .accessibilityIdentifier("browser.bookmark")

                    ShareLink(item: browserModel.currentURL ?? browserModel.homeURL) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    .accessibilityIdentifier("browser.share")

                    Button {
                        openURL(browserModel.currentURL ?? browserModel.homeURL)
                    } label: {
                        Label("Safari", systemImage: "safari")
                    }
                    .accessibilityIdentifier("browser.safari")
                }
            }
            .sheet(isPresented: $isShowingBookmarks) {
                NavigationStack {
                    BookmarksView(
                        bookmarkStore: bookmarkStore,
                        openBookmark: { bookmark in
                            browserModel.navigate(to: bookmark.url)
                            isShowingBookmarks = false
                        },
                        openInSafari: { bookmark in
                            openURL(bookmark.url)
                        }
                    )
                }
            }
        }
    }

    private var watchTab: some View {
        NavigationStack {
            ZStack {
                BrowserWebView(browserModel: watchModel, onExternalURL: { url in
                    openURL(url)
                })
                .ignoresSafeArea(edges: .bottom)

                if watchModel.isLoading {
                    ProgressView("Loading Watch")
                        .padding(20)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .accessibilityIdentifier("watch.loading")
                }

                if let loadError = watchModel.loadError {
                    ContentUnavailableView {
                        Label("Can't Load Watch", systemImage: "wifi.slash")
                    } description: {
                        Text(loadError)
                    } actions: {
                        Button("Try Again") {
                            watchModel.reload()
                        }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("watch.retry")

                        Button("Open in Safari") {
                            openURL(watchModel.currentURL ?? watchModel.homeURL)
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                    .background(.regularMaterial)
                }
            }
            .navigationTitle("Watch")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button {
                        watchModel.loadHome()
                    } label: {
                        Label("Home", systemImage: "house")
                    }
                    .accessibilityIdentifier("watch.home")

                    Button {
                        watchModel.goBack()
                    } label: {
                        Label("Back", systemImage: "chevron.backward")
                    }
                    .disabled(!watchModel.canGoBack)
                    .accessibilityIdentifier("watch.back")

                    Button {
                        watchModel.goForward()
                    } label: {
                        Label("Forward", systemImage: "chevron.forward")
                    }
                    .disabled(!watchModel.canGoForward)
                    .accessibilityIdentifier("watch.forward")

                    Button {
                        watchModel.reload()
                    } label: {
                        Label("Reload", systemImage: "arrow.clockwise")
                    }
                    .accessibilityIdentifier("watch.reload")

                    Spacer()

                    ShareLink(item: watchModel.currentURL ?? watchModel.homeURL) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    .accessibilityIdentifier("watch.share")

                    Button {
                        openURL(watchModel.currentURL ?? watchModel.homeURL)
                    } label: {
                        Label("Safari", systemImage: "safari")
                    }
                    .accessibilityIdentifier("watch.safari")
                }
            }
        }
    }

    private var fansMapTab: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                FansInExileMapView(
                    fanMapStore: fanMapStore,
                    selectedFanPin: $selectedFanPin,
                    pendingCoordinate: $pendingFanCoordinate
                )
                .ignoresSafeArea(edges: .bottom)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Drop a pin with a long press.")
                        .font(.headline)
                    Text(fanMapStore.accountMessage)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding()
            }
            .navigationTitle("Fans in Exile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isShowingCommunityGuidelines = true
                    } label: {
                        Label("Guidelines", systemImage: "checklist")
                    }
                    .accessibilityIdentifier("fans.guidelines")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    HStack {
                        Button {
                            isShowingSupport = true
                        } label: {
                            Label("Support", systemImage: "questionmark.circle")
                        }
                        .accessibilityIdentifier("fans.support")

                        if fanMapStore.isSyncing {
                            ProgressView()
                        } else {
                            Button {
                                fanMapStore.refreshFromCloud()
                            } label: {
                                Label("Refresh", systemImage: "arrow.triangle.2.circlepath")
                            }
                        }
                    }
                }
            }
            .alert("Cloud Sync Unavailable", isPresented: Binding(
                get: { fanMapStore.syncError != nil },
                set: { isPresented in
                    if !isPresented {
                        fanMapStore.syncError = nil
                    }
                }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(fanMapStore.syncError ?? "")
            }
        }
        .sheet(isPresented: $isShowingCommunityGuidelines) {
            NavigationStack {
                CommunityGuidelinesView()
            }
        }
        .sheet(isPresented: $isShowingSupport) {
            NavigationStack {
                SupportView(openURL: openURL)
            }
        }
        .sheet(item: $pendingFanCoordinate) { coordinate in
            NavigationStack {
                AddFanPinView(coordinate: coordinate) { pin in
                    fanMapStore.add(pin)
                    pendingFanCoordinate = nil
                }
            }
            .presentationDetents([.medium, .large])
        }
        .sheet(item: $selectedFanPin) { pin in
            NavigationStack {
                FanPinDetailView(
                    pin: pin,
                    remove: {
                        fanMapStore.remove(pin)
                        selectedFanPin = nil
                    },
                    report: {
                        reportingFanPin = pin
                    }
                )
            }
            .presentationDetents([.medium])
        }
        .sheet(item: $reportingFanPin) { pin in
            NavigationStack {
                ReportFanPinView(pin: pin) { reason, details in
                    fanMapStore.submitReport(for: pin, reason: reason, details: details)
                    reportingFanPin = nil
                    selectedFanPin = nil
                }
            }
            .presentationDetents([.medium, .large])
        }
    }
}

@MainActor
@Observable
private final class BrowserViewModel {
    let homeURL: URL

    var canGoBack = false
    var canGoForward = false
    var currentURL: URL?
    var pageTitle: String?
    var isLoading = true
    var loadError: String?

    weak var webView: WKWebView?

    init(homeURL: URL) {
        self.homeURL = homeURL
        currentURL = homeURL
    }

    func attach(webView: WKWebView) {
        self.webView = webView
        update(from: webView)

        if webView.url == nil {
            loadHome()
        }
    }

    func loadHome() {
        load(url: homeURL)
    }

    func navigate(to url: URL) {
        load(url: url)
    }

    func reload() {
        loadError = nil

        guard let webView else {
            return
        }

        if webView.url == nil {
            loadHome()
        } else {
            webView.reload()
        }
    }

    func goBack() {
        webView?.goBack()
    }

    func goForward() {
        webView?.goForward()
    }

    func update(from webView: WKWebView) {
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        currentURL = webView.url ?? currentURL ?? homeURL
        pageTitle = webView.title ?? pageTitle
        isLoading = webView.isLoading
    }

    func handleStart(using webView: WKWebView) {
        loadError = nil
        update(from: webView)
    }

    func handleFinish(using webView: WKWebView) {
        loadError = nil
        update(from: webView)
    }

    func handleFailure(_ error: Error, using webView: WKWebView) {
        let nsError = error as NSError

        if nsError.domain == NSURLErrorDomain, nsError.code == NSURLErrorCancelled {
            return
        }

        loadError = nsError.localizedDescription
        update(from: webView)
        isLoading = false
    }

    private func load(url: URL) {
        loadError = nil
        currentURL = url
        webView?.load(URLRequest(url: url))
    }
}

@MainActor
@Observable
private final class BookmarkStore {
    private let storageKey = "savedBookmarks"

    var bookmarks: [Bookmark] = []

    init() {
        load()
    }

    func contains(url: URL) -> Bool {
        bookmarks.contains { $0.url == url }
    }

    func toggleBookmark(url: URL, title: String) {
        if let index = bookmarks.firstIndex(where: { $0.url == url }) {
            bookmarks.remove(at: index)
            save()
        } else {
            let bookmark = Bookmark(title: title, url: url)
            bookmarks.insert(bookmark, at: 0)
            save()

            Task {
                await refreshBookmarkContent(id: bookmark.id, fallbackTitle: title, url: url)
            }
        }
    }

    func remove(_ bookmark: Bookmark) {
        bookmarks.removeAll { $0.id == bookmark.id }
        save()
    }

    func refresh(_ bookmark: Bookmark) {
        Task {
            await refreshBookmarkContent(id: bookmark.id, fallbackTitle: bookmark.title, url: bookmark.url)
        }
    }

    private func refreshBookmarkContent(id: UUID, fallbackTitle: String, url: URL) async {
        do {
            let (data, _) = try await URLSession.shared.data(from: url)

            guard let html = String(data: data, encoding: .utf8) else {
                return
            }

            let extracted = BookmarkExtractor.extract(from: html, fallbackTitle: fallbackTitle)

            guard let index = bookmarks.firstIndex(where: { $0.id == id }) else {
                return
            }

            bookmarks[index].title = extracted.title
            bookmarks[index].excerpt = extracted.excerpt
            bookmarks[index].offlineText = extracted.offlineText
            bookmarks[index].savedAt = .now
            save()
        } catch {
            guard let index = bookmarks.firstIndex(where: { $0.id == id }) else {
                return
            }

            if bookmarks[index].excerpt == nil {
                bookmarks[index].excerpt = "Saved without offline text. Open the page online to refresh it."
                save()
            }
        }
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([Bookmark].self, from: data)
        else {
            return
        }

        bookmarks = decoded
    }

    private func save() {
        guard let encoded = try? JSONEncoder().encode(bookmarks) else {
            return
        }

        UserDefaults.standard.set(encoded, forKey: storageKey)
    }
}

private struct Bookmark: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    let url: URL
    var excerpt: String?
    var offlineText: String?
    var savedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        url: URL,
        excerpt: String? = nil,
        offlineText: String? = nil,
        savedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.url = url
        self.excerpt = excerpt
        self.offlineText = offlineText
        self.savedAt = savedAt
    }
}

private struct BookmarksView: View {
    let bookmarkStore: BookmarkStore
    let openBookmark: (Bookmark) -> Void
    let openInSafari: (Bookmark) -> Void
    @State private var searchText = ""
    @State private var selectedBookmark: Bookmark?

    var body: some View {
        Group {
            if filteredBookmarks.isEmpty, searchText.isEmpty {
                ContentUnavailableView {
                    Label("No Saved Pages", systemImage: "bookmark.slash")
                } description: {
                    Text("Save articles and pages from Motown Exile to build a searchable reading list.")
                }
            } else if filteredBookmarks.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                List {
                    ForEach(filteredBookmarks) { bookmark in
                        VStack(alignment: .leading, spacing: 8) {
                            Button {
                                selectedBookmark = bookmark
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(bookmark.title)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    if let excerpt = bookmark.excerpt, !excerpt.isEmpty {
                                        Text(excerpt)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(3)
                                    }
                                    Text(bookmark.url.absoluteString)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(.plain)

                            HStack {
                                Button("Open in App") {
                                    openBookmark(bookmark)
                                }
                                .buttonStyle(.borderedProminent)

                                Button("Safari") {
                                    openInSafari(bookmark)
                                }
                                .buttonStyle(.bordered)

                                Button("Refresh") {
                                    bookmarkStore.refresh(bookmark)
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            bookmarkStore.remove(filteredBookmarks[index])
                        }
                    }
                }
            }
        }
        .navigationTitle("Saved Pages")
        .searchable(text: $searchText, prompt: "Search saved pages")
        .sheet(item: $selectedBookmark) { bookmark in
            NavigationStack {
                BookmarkDetailView(
                    bookmark: bookmark,
                    openBookmark: { openBookmark(bookmark) },
                    openInSafari: { openInSafari(bookmark) },
                    refresh: { bookmarkStore.refresh(bookmark) }
                )
            }
        }
    }

    private var filteredBookmarks: [Bookmark] {
        guard !searchText.isEmpty else {
            return bookmarkStore.bookmarks
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            return bookmarkStore.bookmarks
        }

        return bookmarkStore.bookmarks.filter { bookmark in
            let haystacks = [
                bookmark.title,
                bookmark.url.absoluteString,
                bookmark.excerpt ?? "",
                bookmark.offlineText ?? ""
            ]

            return haystacks.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }
}

private struct BookmarkDetailView: View {
    let bookmark: Bookmark
    let openBookmark: () -> Void
    let openInSafari: () -> Void
    let refresh: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(bookmark.title)
                    .font(.title2.weight(.semibold))

                Text(bookmark.url.absoluteString)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)

                Text("Saved \(bookmark.savedAt.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let excerpt = bookmark.excerpt, !excerpt.isEmpty {
                    Text(excerpt)
                        .font(.headline)
                }

                Divider()

                if let offlineText = bookmark.offlineText, !offlineText.isEmpty {
                    Text(offlineText)
                        .font(.body)
                        .textSelection(.enabled)
                } else {
                    ContentUnavailableView {
                        Label("Offline Text Unavailable", systemImage: "doc.text.magnifyingglass")
                    } description: {
                        Text("Refresh this saved page while online to cache readable text in the app.")
                    } actions: {
                        Button("Refresh Saved Copy") {
                            refresh()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Saved Copy")
        .toolbar {
            ToolbarItemGroup(placement: .bottomBar) {
                Button("Open in App") {
                    openBookmark()
                }
                .buttonStyle(.borderedProminent)

                Button("Safari") {
                    openInSafari()
                }
                .buttonStyle(.bordered)

                Button("Refresh") {
                    refresh()
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

@MainActor
@Observable
private final class FanPinStore {
    private let storageKey = "fanPins"
    private let recordType = "FanPin"
    private let reportRecordType = "FanPinReport"
    private let database = CKContainer.default().publicCloudDatabase

    var pins: [FanPin] = []
    var isSyncing = false
    var syncError: String?
    var accountStatus: CKAccountStatus = .couldNotDetermine

    init() {
        load()
        refreshAccountStatus()
        refreshFromCloud()
    }

    func add(_ pin: FanPin) {
        pins.insert(pin, at: 0)
        save()

        Task {
            await upload(pin)
        }
    }

    func remove(_ pin: FanPin) {
        pins.removeAll { $0.id == pin.id }
        save()

        guard let recordName = pin.recordName else {
            return
        }

        Task {
            await delete(recordName: recordName)
        }
    }

    func refreshFromCloud() {
        Task {
            await checkAccountStatus()
            await fetchPins()
        }
    }

    func refreshAccountStatus() {
        Task {
            await checkAccountStatus()
        }
    }

    func submitReport(for pin: FanPin, reason: FanPinReportReason, details: String) {
        Task {
            await report(pin: pin, reason: reason, details: details)
        }
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([FanPin].self, from: data)
        else {
            return
        }

        pins = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(pins) else {
            return
        }

        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func fetchPins() async {
        isSyncing = true
        defer { isSyncing = false }

        do {
            let query = CKQuery(recordType: recordType, predicate: NSPredicate(value: true))
            query.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

            let records = try await database.records(matching: query, inZoneWith: nil)
            var cloudPins: [FanPin] = []
            for (_, result) in records.matchResults {
                guard case let .success(record) = result, let pin = try? FanPin(record: record) else {
                    continue
                }

                cloudPins.append(pin)
            }
            let localOnlyPins = pins.filter { $0.recordName == nil }

            pins = merge(local: localOnlyPins, remote: cloudPins)
            save()
            syncError = nil
        } catch {
            syncError = error.localizedDescription
        }
    }

    private func upload(_ pin: FanPin) async {
        isSyncing = true
        defer { isSyncing = false }

        do {
            let savedRecord = try await database.save(pin.record)
            if let index = pins.firstIndex(where: { $0.id == pin.id }) {
                pins[index].recordName = savedRecord.recordID.recordName
                save()
            }
            syncError = nil
        } catch {
            syncError = error.localizedDescription
        }
    }

    private func delete(recordName: String) async {
        isSyncing = true
        defer { isSyncing = false }

        do {
            _ = try await database.deleteRecord(withID: CKRecord.ID(recordName: recordName))
            syncError = nil
        } catch {
            syncError = error.localizedDescription
        }
    }

    private func report(pin: FanPin, reason: FanPinReportReason, details: String) async {
        isSyncing = true
        defer { isSyncing = false }

        do {
            let record = CKRecord(recordType: reportRecordType)
            record["pinRecordName"] = (pin.recordName ?? pin.id.uuidString) as CKRecordValue
            record["pinID"] = pin.id.uuidString as CKRecordValue
            record["reason"] = reason.rawValue as CKRecordValue
            record["details"] = details as CKRecordValue
            record["createdAt"] = Date() as CKRecordValue
            _ = try await database.save(record)
            syncError = nil
        } catch {
            syncError = error.localizedDescription
        }
    }

    private func merge(local: [FanPin], remote: [FanPin]) -> [FanPin] {
        var merged = remote
        let existingRecordNames = Set(remote.compactMap(\.recordName))

        for pin in local where pin.recordName == nil || !existingRecordNames.contains(pin.recordName ?? "") {
            merged.append(pin)
        }

        return merged.sorted { $0.createdAt > $1.createdAt }
    }

    private func checkAccountStatus() async {
        do {
            accountStatus = try await CKContainer.default().accountStatus()
        } catch {
            accountStatus = .couldNotDetermine
        }
    }

    var accountMessage: String {
        switch accountStatus {
        case .available:
            return "Show where you're following Detroit sports from and add your fandom note."
        case .noAccount:
            return "You can browse public fan pins, but posting requires being signed into iCloud."
        case .restricted:
            return "This device is restricted from using iCloud posting. You can still browse public fan pins."
        case .temporarilyUnavailable:
            return "iCloud is temporarily unavailable, so posting may fail right now."
        case .couldNotDetermine:
            return "Public fan pins sync through iCloud. If posting fails, check your iCloud status."
        @unknown default:
            return "Public fan pins depend on iCloud availability."
        }
    }
}

private struct FanPin: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let city: String
    let teams: String
    let note: String
    let latitude: Double
    let longitude: Double
    let createdAt: Date
    var recordName: String?

    init(
        id: UUID = UUID(),
        name: String,
        city: String,
        teams: String,
        note: String,
        coordinate: CLLocationCoordinate2D,
        createdAt: Date = .now,
        recordName: String? = nil
    ) {
        self.id = id
        self.name = name
        self.city = city
        self.teams = teams
        self.note = note
        latitude = coordinate.latitude
        longitude = coordinate.longitude
        self.createdAt = createdAt
        self.recordName = recordName
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    init(record: CKRecord) throws {
        guard
            let name = record["name"] as? String,
            let city = record["city"] as? String,
            let teams = record["teams"] as? String,
            let note = record["note"] as? String,
            let latitude = record["latitude"] as? Double,
            let longitude = record["longitude"] as? Double,
            let createdAt = record["createdAt"] as? Date
        else {
            throw CKError(.partialFailure)
        }

        self.id = UUID(uuidString: record["id"] as? String ?? "") ?? UUID()
        self.name = name
        self.city = city
        self.teams = teams
        self.note = note
        self.latitude = latitude
        self.longitude = longitude
        self.createdAt = createdAt
        self.recordName = record.recordID.recordName
    }

    var record: CKRecord {
        let recordID = recordName.map { CKRecord.ID(recordName: $0) }
        let record = recordID.map { CKRecord(recordType: "FanPin", recordID: $0) } ?? CKRecord(recordType: "FanPin")
        record["id"] = id.uuidString as CKRecordValue
        record["name"] = name as CKRecordValue
        record["city"] = city as CKRecordValue
        record["teams"] = teams as CKRecordValue
        record["note"] = note as CKRecordValue
        record["latitude"] = latitude as CKRecordValue
        record["longitude"] = longitude as CKRecordValue
        record["createdAt"] = createdAt as CKRecordValue
        return record
    }
}

private struct AddFanPinView: View {
    let coordinate: CLLocationCoordinate2D
    let save: (FanPin) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var city = ""
    @State private var teams = "Lions, Tigers, Pistons, Wings"
    @State private var note = ""
    @State private var acceptsPublicPosting = false

    var body: some View {
        Form {
            Section("Fan") {
                TextField("Name or handle", text: $name)
                TextField("City / region", text: $city)
                TextField("Teams you follow", text: $teams)
            }

            Section("Exile Note") {
                TextField("How did you end up following Detroit from there?", text: $note, axis: .vertical)
                    .lineLimit(3...6)
                Text("Keep it respectful. This pin and note are visible to other users.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Pin") {
                Text(coordinateSummary)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Community") {
                Toggle("I understand this pin is public to other Motown Exile users.", isOn: $acceptsPublicPosting)
            }

            if let validationMessage {
                Section("Needs Attention") {
                    Text(validationMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Drop Your Pin")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    save(
                        FanPin(
                            name: trimmed(name, fallback: "Anonymous Fan"),
                            city: trimmed(city, fallback: "Somewhere in exile"),
                            teams: trimmed(teams, fallback: "Detroit sports"),
                            note: trimmed(note, fallback: "Following Detroit from afar."),
                            coordinate: coordinate
                        )
                    )
                }
                .disabled(validationMessage != nil)
            }
        }
    }

    private var coordinateSummary: String {
        "\(coordinate.latitude.formatted(.number.precision(.fractionLength(3)))), \(coordinate.longitude.formatted(.number.precision(.fractionLength(3))))"
    }

    private func trimmed(_ value: String, fallback: String) -> String {
        let result = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return result.isEmpty ? fallback : result
    }

    private var validationMessage: String? {
        let cleanedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

        if cleanedCity.isEmpty {
            return "Add the city or region you're following Detroit from."
        }

        if cleanedNote.count < 12 {
            return "Add a slightly more specific exile note so the pin feels real."
        }

        if cleanedName.count > 40 || cleanedCity.count > 60 || teams.count > 80 || cleanedNote.count > 280 {
            return "Keep entries concise: name 40, city 60, teams 80, note 280 characters."
        }

        if !acceptsPublicPosting {
            return "Confirm that you understand this pin is public."
        }

        return nil
    }
}

private struct FanPinDetailView: View {
    let pin: FanPin
    let remove: () -> Void
    let report: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            Section("Fan") {
                LabeledContent("Name", value: pin.name)
                LabeledContent("Location", value: pin.city)
                LabeledContent("Teams", value: pin.teams)
            }

            Section("Exile Note") {
                Text(pin.note)
            }

            Section("Pinned") {
                Text(pin.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(pin.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Report Pin", role: .destructive) {
                        dismiss()
                        report()
                    }

                    Button("Remove My Local Copy", role: .destructive) {
                        remove()
                        dismiss()
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
    }
}

private enum FanPinReportReason: String, CaseIterable, Identifiable {
    case spam = "Spam"
    case harassment = "Harassment"
    case offensive = "Offensive Content"
    case fake = "Fake or Misleading"
    case other = "Other"

    var id: String { rawValue }
}

private struct ReportFanPinView: View {
    let pin: FanPin
    let submit: (FanPinReportReason, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var reason: FanPinReportReason = .spam
    @State private var details = ""

    var body: some View {
        Form {
            Section("Pin") {
                Text(pin.name)
                Text(pin.city)
                    .foregroundStyle(.secondary)
            }

            Section("Reason") {
                Picker("Reason", selection: $reason) {
                    ForEach(FanPinReportReason.allCases) { reason in
                        Text(reason.rawValue).tag(reason)
                    }
                }
                .pickerStyle(.inline)
            }

            Section("Details") {
                TextField("Optional details for moderation", text: $details, axis: .vertical)
                    .lineLimit(3...5)
                Text("Reports are sent to moderation review.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Report Pin")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Send") {
                    submit(reason, details.trimmingCharacters(in: .whitespacesAndNewlines))
                }
            }
        }
    }
}

private struct CommunityGuidelinesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            Section("What Belongs Here") {
                Text("Share where you're following Detroit sports from and add a real note about your fandom.")
                Text("Use a city or region that represents where you actually watch from.")
            }

            Section("What Doesn't") {
                Text("No harassment, threats, slurs, or sexual content.")
                Text("No spam, ads, impersonation, or fake locations.")
                Text("No private personal information about yourself or anyone else.")
            }

            Section("Moderation") {
                Text("Pins are public to other app users.")
                Text("Reported pins may be reviewed and removed.")
                Text("Repeated abuse may lead to future posting restrictions.")
            }

            Section("Support") {
                Text("For moderation or support issues, use the app's support contact listed in App Store Connect and your support site.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Community Rules")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    dismiss()
                }
            }
        }
    }
}

private struct SupportView: View {
    let openURL: OpenURLAction
    @Environment(\.dismiss) private var dismiss

    private let siteURL = URL(string: "https://motownexile.com")!
    private let supportURL = URL(string: "https://www.motownexile.com/support/")!
    private let privacyPolicyURL = URL(string: "https://www.motownexile.com/privacy-policy/")!

    var body: some View {
        List {
            Section("Get Help") {
                Text("Use this screen when the fan map cannot post, when you need help with saved pages, or when moderation issues come up.")
                    .foregroundStyle(.secondary)

                Button {
                    openURL(supportURL)
                } label: {
                    Label("Open Support", systemImage: "lifepreserver")
                }

                Button {
                    openURL(siteURL)
                } label: {
                    Label("Open Motown Exile", systemImage: "globe")
                }
            }

            Section("Cloud Posting") {
                Text("Posting a public pin requires iCloud access on the device.")
                Text("If browsing works but posting fails, confirm that iCloud is signed in and available in Settings.")
                    .foregroundStyle(.secondary)
            }

            Section("Moderation") {
                Text("Use the report flow on any public pin if it is abusive, fake, spammy, or inappropriate.")
                Text("Reported pins should be reviewed outside the app as part of your moderation process.")
                    .foregroundStyle(.secondary)
            }

            Section("Privacy") {
                Button {
                    openURL(privacyPolicyURL)
                } label: {
                    Label("Open Privacy Policy", systemImage: "hand.raised")
                }
            }

            Section("Submission") {
                Text("Set the App Store Connect Support URL to a real support page on your site before submission.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Support")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    dismiss()
                }
            }
        }
    }
}

private struct FansInExileMapView: UIViewRepresentable {
    let fanMapStore: FanPinStore
    @Binding var selectedFanPin: FanPin?
    @Binding var pendingCoordinate: CLLocationCoordinate2D?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView(frame: .zero)
        mapView.delegate = context.coordinator
        mapView.showsCompass = true
        mapView.register(MKMarkerAnnotationView.self, forAnnotationViewWithReuseIdentifier: Coordinator.reuseIdentifier)

        let longPress = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleLongPress(_:)))
        longPress.minimumPressDuration = 0.45
        mapView.addGestureRecognizer(longPress)

        let region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 39.5, longitude: -96.0),
            span: MKCoordinateSpan(latitudeDelta: 75, longitudeDelta: 110)
        )
        mapView.setRegion(region, animated: false)
        context.coordinator.applyAnnotations(to: mapView, pins: fanMapStore.pins)
        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.applyAnnotations(to: mapView, pins: fanMapStore.pins)
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        static let reuseIdentifier = "FanPin"

        var parent: FansInExileMapView

        init(_ parent: FansInExileMapView) {
            self.parent = parent
        }

        func applyAnnotations(to mapView: MKMapView, pins: [FanPin]) {
            let existing = mapView.annotations.compactMap { $0 as? FanPinAnnotation }
            let incomingIDs = Set(pins.map(\.id))

            for annotation in existing where !incomingIDs.contains(annotation.pin.id) {
                mapView.removeAnnotation(annotation)
            }

            let existingIDs = Set(existing.map(\.pin.id))
            for pin in pins where !existingIDs.contains(pin.id) {
                mapView.addAnnotation(FanPinAnnotation(pin: pin))
            }
        }

        @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
            guard gesture.state == .began, let mapView = gesture.view as? MKMapView else {
                return
            }

            let point = gesture.location(in: mapView)
            parent.pendingCoordinate = mapView.convert(point, toCoordinateFrom: mapView)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard let annotation = annotation as? FanPinAnnotation else {
                return nil
            }

            let view = mapView.dequeueReusableAnnotationView(withIdentifier: Self.reuseIdentifier, for: annotation) as? MKMarkerAnnotationView
            view?.glyphImage = UIImage(systemName: "d.circle.fill")
            view?.markerTintColor = .systemBlue
            view?.canShowCallout = false
            return view
        }

        func mapView(_ mapView: MKMapView, didSelect annotation: MKAnnotation) {
            guard let fanAnnotation = annotation as? FanPinAnnotation else {
                return
            }

            parent.selectedFanPin = fanAnnotation.pin
            mapView.deselectAnnotation(annotation, animated: false)
        }
    }
}

private final class FanPinAnnotation: NSObject, MKAnnotation {
    let pin: FanPin

    init(pin: FanPin) {
        self.pin = pin
    }

    var coordinate: CLLocationCoordinate2D {
        pin.coordinate
    }

    var title: String? {
        pin.name
    }

    var subtitle: String? {
        pin.city
    }
}

extension CLLocationCoordinate2D: @retroactive Identifiable {
    public var id: String {
        "\(latitude),\(longitude)"
    }
}

private enum BookmarkExtractor {
    static func extract(from html: String, fallbackTitle: String) -> (title: String, excerpt: String, offlineText: String) {
        let title = capture(firstMatchFor: "<title[^>]*>(.*?)</title>", in: html) ?? fallbackTitle
        let body = strippedReadableText(from: html)
        let excerpt = body.split(separator: "\n").first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }).map(String.init) ?? "Saved for offline reading."
        let offlineText = String(body.prefix(12000))
        return (
            title: decodedHTML(title).trimmingCharacters(in: .whitespacesAndNewlines),
            excerpt: decodedHTML(excerpt).trimmingCharacters(in: .whitespacesAndNewlines),
            offlineText: decodedHTML(offlineText).trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }

    private static func strippedReadableText(from html: String) -> String {
        var text = html
        let patterns = [
            "<script[\\s\\S]*?</script>",
            "<style[\\s\\S]*?</style>",
            "<noscript[\\s\\S]*?</noscript>",
            "<[^>]+>"
        ]

        for pattern in patterns {
            text = text.replacingOccurrences(of: pattern, with: "\n", options: [.regularExpression, .caseInsensitive])
        }

        text = text.replacingOccurrences(of: "[ \\t]+", with: " ", options: .regularExpression)
        text = text.replacingOccurrences(of: "\\n{2,}", with: "\n\n", options: .regularExpression)
        return text
    }

    private static func capture(firstMatchFor pattern: String, in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }

        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard
            let match = regex.firstMatch(in: text, options: [], range: range),
            match.numberOfRanges > 1,
            let captureRange = Range(match.range(at: 1), in: text)
        else {
            return nil
        }

        return String(text[captureRange])
    }

    private static func decodedHTML(_ text: String) -> String {
        guard let data = text.data(using: .utf8) else {
            return text
        }

        let options: [NSAttributedString.DocumentReadingOptionKey: Any] = [
            .documentType: NSAttributedString.DocumentType.html,
            .characterEncoding: String.Encoding.utf8.rawValue
        ]

        return (try? NSAttributedString(data: data, options: options, documentAttributes: nil).string) ?? text
    }
}

private struct BrowserWebView: UIViewRepresentable {
    let browserModel: BrowserViewModel
    var onExternalURL: ((URL) -> Void)? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(browserModel: browserModel, onExternalURL: onExternalURL)
    }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero)
        webView.allowsBackForwardNavigationGestures = true
        webView.navigationDelegate = context.coordinator
        browserModel.attach(webView: webView)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        browserModel.attach(webView: uiView)
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let browserModel: BrowserViewModel
        private let onExternalURL: ((URL) -> Void)?

        init(browserModel: BrowserViewModel, onExternalURL: ((URL) -> Void)?) {
            self.browserModel = browserModel
            self.onExternalURL = onExternalURL
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }
            let scheme = url.scheme?.lowercased() ?? ""
            if scheme == "https" || scheme == "http" || scheme == "about" || scheme == "blob" {
                decisionHandler(.allow)
            } else {
                decisionHandler(.cancel)
                onExternalURL?(url)
            }
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            browserModel.handleStart(using: webView)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            browserModel.handleFinish(using: webView)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            browserModel.handleFailure(error, using: webView)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            browserModel.handleFailure(error, using: webView)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            browserModel.handleFailure(URLError(.networkConnectionLost), using: webView)
        }
    }
}

#Preview {
    ContentView()
}
