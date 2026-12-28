//
//  RepoManager.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-02.
//

import SwiftUI

// https://medium.com/swlh/decoding-a-json-field-that-could-be-string-or-double-with-swift-f6ea6a2babf8
enum StringOrDouble: Decodable, Encodable, Equatable {
    case string(String)
    case double(Double)

    init(from decoder: Decoder) throws {
        do {
            let container = try decoder.singleValueContainer()
            if let double = try? container.decode(Double.self) {
                self = .double(double)
            } else if let string = try? container.decode(String.self) {
                self = .string(string)
            } else {
                throw Error.couldNotFindStringOrDouble
            }
        } catch {
            throw Error.couldNotFindStringOrDouble
        }
    }

    enum Error: Swift.Error {
        case couldNotFindStringOrDouble
    }
    
    func toString() -> String {
        switch self {
        case .string(let stringValue):
            return stringValue
        case .double(let doubleValue):
            return String(doubleValue)
        }
    }
}

struct Repo: Decodable, Equatable, Hashable {
    var name: String?
    var website: String?
    var iconURL: String?
    var headerURL: String?
    var featuredApps: [String]?
    var tintColor: String?
    var apps: [Application]
    var news: [News]?

    enum CodingKeys: String, CodingKey {
        case name, iconURL, headerURL, featuredApps, tintColor, apps, news
    }
}
struct RepoMemory: Identifiable {
    var id: UUID { stableUUID(for: "repo|" + url) }
    var url: String
    var data: Repo
}

struct BadRepoMemory: Identifiable {
    var id: UUID { stableUUID(for: "badrepo|" + url) }
    var url: String
}

struct ErrorMemory: Identifiable {
    var id: UUID { stableUUID(for: "error|" + url) }
    var url: String
    var data: Repo
}

struct Version: Codable, Equatable {
    var absoluteVersion: String?
    var version: String
    var date: String
    var localizedDescription: String?
    var downloadURL: String
    var size: StringOrDouble?
    var minOSVersion: String?
    var maxOSVersion: String?
}

struct News: Codable, Hashable {
    var title : String?
    var caption: String?
    var date: String?
    var tintColor: String?
    var imageURL: String?
    var url: String?
    var appID: String?
}

struct Application: Codable, Identifiable, Hashable {
    // Kararli kimlik: ayni uygulama (bundle id + indirme URL'si) her taramada
    // ayni UUID'yi alir; liste farklari korunur, arayuz yeniden cizilmez.
    var id: UUID {
        stableUUID(for: "app|" + (bundleIdentifier ?? "") + "|" + (downloadURL ?? "") + "|" + name)
    }
    var name: String
    var subtitle: String?
    var bundleIdentifier: String?
    var version: String?
    var versionDate: String?
    var size: StringOrDouble?
    var downloadURL: String?
    var developerName: String?
    var localizedDescription: String?
    var tintColor: String?
    var iconURL: String
    var screenshotURLs: [String]?
    var versions: [Version]?
    var minOSVersion: String?
    var maxOSVersion: String?

    enum CodingKeys: String, CodingKey {
        case name, subtitle, bundleIdentifier, version, versionDate, size, downloadURL, developerName, localizedDescription, tintColor, iconURL, screenshotURLs, versions, minOSVersion, maxOSVersion
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

let decoder = JSONDecoder()

class RepositoryManager: ObservableObject {
    @AppStorage("repos") var RepoList: [String] = [
        "https://raw.githubusercontent.com/TheResonanceTeam/.default-sources/main/haxi0_2.0.json",
        "https://raw.githubusercontent.com/TheResonanceTeam/.default-sources/main/BonnieRepo_2.0.json",
        "https://raw.githubusercontent.com/TheResonanceTeam/.default-sources/main/ResonanceTeamRepo.json"
    ]
    @Published var ReposData: [RepoMemory] = [] {
        didSet { rebuildAllApps() }
    }
    @Published var BadRepos: [BadRepoMemory] = []
    // Tum depolardaki uygulamalar tek kez duzlestirilir; her ekranda flatMap tekrarlanmaz.
    @Published private(set) var allApps: [Application] = []
    // Guncellemesi olan uygulamalar tek yerde, veri degisince bir kez hesaplanir.
    @Published private(set) var updateApps: [Application] = []
    // TrollStore ile yonetilen (TrollStore uygulamalari) guncellemeler.
    @Published private(set) var trollStoreUpdateApps: [Application] = []
    // App Store'dan yuklenmis ama repoda daha yeni surumu olan uygulamalar.
    @Published private(set) var appStoreUpdateApps: [Application] = []
    // Uygulama kimligi -> geldigi kaynak adi (guncelleme ekraninda gosterilir).
    private(set) var repoNameByAppId: [UUID: String] = [:]
    func repoName(for app: Application) -> String {
        return repoNameByAppId[app.id] ?? ""
    }
    // Kurulu uygulamalar arka planda yuklenir; acilis aninda ana is parcacigini bloklamaz.
    @Published var InstalledApps: [BundledApp] = [] {
        didSet {
            installedIndex = Dictionary(uniqueKeysWithValues: InstalledApps.map { ($0.id, $0) })
            recomputeUpdates()
        }
    }
    private var installedIndex: [String: BundledApp] = [:]
    
    @Published var hasFetchedRepos: Bool = false
    @Published var hasFinishedFetchingRepos: Bool = false
    
    @Published var isInstallingApp = false
    @Published var isDownloadingApp = false
    
    // bundleID -> App Store'daki minimum iOS surumu (bos deger: App Store'da bulunamadi).
    @Published var storeMinimumOS: [String: String] = [:]
    
    private let storeCacheKey = "storeMinimumOSCache"
    private let storeCacheTTL: TimeInterval = 24 * 60 * 60
    private var storeLookupsInFlight: Set<String> = []
    private var lastFetchDate: Date = .distantPast
    private var isFetching = false
    private let workQueue = DispatchQueue(label: "com.trollapps.repo.work", qos: .userInitiated)
    private let fetchSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20
        config.timeoutIntervalForResource = 45
        config.urlCache = URLCache(memoryCapacity: 16 * 1024 * 1024, diskCapacity: 100 * 1024 * 1024, diskPath: "TrollAppsRepos")
        config.requestCachePolicy = .useProtocolCachePolicy
        return URLSession(configuration: config)
    }()
    
    init() {
        refreshInstalledApps()
    }
    
    private func rebuildAllApps() {
        var seen = Set<UUID>()
        var flat: [Application] = []
        var names: [UUID: String] = [:]
        flat.reserveCapacity(ReposData.reduce(0) { $0 + $1.data.apps.count })
        for repo in ReposData {
            let repoName = repo.data.name ?? "UNNAMED_REPO"
            for app in repo.data.apps where !seen.contains(app.id) {
                seen.insert(app.id)
                flat.append(app)
                names[app.id] = repoName
            }
        }
        repoNameByAppId = names
        allApps = flat
        recomputeUpdates()
    }
    
    // Guncellemesi olan uygulamalari tek seferde hesaplar; ekranlar her cizimde
    // binlerce uygulama icin yeniden hesaplama yapmaz.
    private func recomputeUpdates() {
        let updates = allApps
            .filter { isUpdateAvailable($0) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        updateApps = updates
        // App Store'dan yuklenmis (TrollStore ile yonetilmeyen) uygulamalarin
        // repolarda daha yeni surumu varsa ayri listeye alinir.
        appStoreUpdateApps = updates.filter { app in
            guard let id = app.bundleIdentifier else { return false }
            return IsAppInstalled(id) && !IsTrollStoreManaged(id)
        }
        trollStoreUpdateApps = updates.filter { app in
            guard let id = app.bundleIdentifier else { return false }
            return IsAppInstalled(id) && IsTrollStoreManaged(id)
        }
    }
    
    // Kurulu uygulama listesini arka planda okur ve ana is parcaciginda yayinlar.
    func refreshInstalledApps() {
        workQueue.async { [weak self] in
            let apps = GetApps()
            DispatchQueue.main.async {
                self?.InstalledApps = apps
            }
        }
    }
    
    func fetchRepos(force: Bool = false) {
        if isFetching { return }
        if !force && Date().timeIntervalSince(lastFetchDate) < 20 && hasFinishedFetchingRepos { return }
        isFetching = true
        lastFetchDate = Date()
        self.hasFetchedRepos = true
        fetchRepos(RepoList) { fetchedResults, errors in
            self.ReposData = fetchedResults
            self.BadRepos = errors
            
            // Yenilikler akisi ve gizli uygulama sinirlari artik O(n) tek pass'te
            // hesaplanir; SwiftUI yayinlari ana is parcaciginda kalir.
            let results = fetchedResults
            let all = results.flatMap { $0.data.apps }
            NewAppsManager.shared.scan(results)
            HiddenAppsManager.shared.learnBundleIds(from: all)
            
            self.hasFinishedFetchingRepos = true
            self.isFetching = false
        }
    }
    
    // Kurulu uygulamalarin App Store'daki minimum iOS surumunu toplu halde tazeler.
    // Onbellekte taze kaydi olanlar tekrar sorulmaz; ag hatasi onbellege yazilmaz.
    func refreshStoreMinimumOS(for bundleIDs: [String]) {
        var pending: [String] = []
        var seen: Set<String> = []
        let cache = loadStoreCache()
        
        for bundleID in bundleIDs {
            let id = bundleID.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !id.isEmpty, !seen.contains(id) else { continue }
            seen.insert(id)
            
            if isStoreCacheEntryStale(cache[id]) {
                pending.append(id)
            } else {
                let cachedMinOS = cachedStoreMinimumOS(cache[id])
                if !cachedMinOS.isEmpty {
                    DispatchQueue.main.async {
                        self.storeMinimumOS[id] = cachedMinOS
                    }
                }
            }
        }
        
        // Ayni anda calisan cagrilar ayni kimligi ikinci kez sorgulamasin.
        let idsToFetch = pending.filter { !self.storeLookupsInFlight.contains($0) }
        guard !idsToFetch.isEmpty else { return }
        self.storeLookupsInFlight.formUnion(idsToFetch)
        
        let region: String
        if #available(iOS 16.0, *) {
            region = Locale.current.region?.identifier ?? "US"
        } else {
            region = Locale.current.regionCode ?? "US"
        }
        
        // Apple lookup ucnoktasi tek istekte sinirli sayida kimlik kabul ediyor: 20'lik parcalar.
        for chunkStart in stride(from: 0, to: idsToFetch.count, by: 20) {
            let chunk = Array(idsToFetch[chunkStart..<min(chunkStart + 20, idsToFetch.count)])
            let bundleIdParameter = chunk.joined(separator: ",")
            
            guard let url = URL(string: "https://itunes.apple.com/lookup?bundleId=\(bundleIdParameter)&country=\(region.lowercased())&entity=software") else {
                self.storeLookupsInFlight.subtract(chunk)
                continue
            }
            
            URLSession.shared.dataTask(with: url) { data, _, error in
                guard error == nil, let data = data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let results = json["results"] as? [[String: Any]] else {
                    // Ag/ayristirma hatasi: onbellege yazma, sonraki denemede tekrar sor.
                    DispatchQueue.main.async {
                        self.storeLookupsInFlight.subtract(chunk)
                    }
                    return
                }
                
                var found: [String: String] = [:]
                for result in results {
                    if let bundleID = result["bundleId"] as? String,
                       let minimumOSVersion = result["minimumOsVersion"] as? String {
                        found[bundleID] = minimumOSVersion
                    }
                }
                
                DispatchQueue.main.async {
                    var updatedCache = self.loadStoreCache()
                    let epoch = Int(Date().timeIntervalSince1970)
                    
                    for bundleID in chunk {
                        let minimumOSVersion = found[bundleID] ?? ""
                        updatedCache[bundleID] = "\(minimumOSVersion)|\(epoch)"
                        
                        if !minimumOSVersion.isEmpty {
                            self.storeMinimumOS[bundleID] = minimumOSVersion
                        }
                    }
                    
                    self.saveStoreCache(updatedCache)
                    self.storeLookupsInFlight.subtract(chunk)
                }
            }.resume()
        }
    }
    
    // UserDefaults'taki "minOS|epoch" bicimli onbellegi okur.
    private func loadStoreCache() -> [String: String] {
        return UserDefaults.standard.dictionary(forKey: storeCacheKey) as? [String: String] ?? [:]
    }
    
    private func saveStoreCache(_ cache: [String: String]) {
        UserDefaults.standard.set(cache, forKey: storeCacheKey)
    }
    
    // Onbellek kaydindan minimum iOS surumunu cikarir (bos dize: App Store'da yok).
    private func cachedStoreMinimumOS(_ entry: String?) -> String {
        guard let entry = entry else { return "" }
        return entry.components(separatedBy: "|").first ?? ""
    }
    
    // Kaydin yasi TTL'i gectiyse (veya kayit bozuksa) tazeleme gerekir.
    private func isStoreCacheEntryStale(_ entry: String?) -> Bool {
        guard let entry = entry,
              let epochString = entry.components(separatedBy: "|").dropFirst().first,
              let epoch = Double(epochString) else { return true }
        return Date().timeIntervalSince1970 - epoch > storeCacheTTL
    }
    
    // Tek bir kaynak ekler (eski URL scheme uyumlulugu icin korunur).
    func addRepo(_ repoURL: String, alertManager: AlertManager, completion: @escaping () -> Void) {
        let urls = parseSourceURLs(from: repoURL)
        guard !urls.isEmpty else {
            completion()
            return
        }
        addRepos(urls, alertManager: alertManager) { _, _ in completion() }
    }
    
    // Toplu kaynak ekleme: her URL ayri bir kaynak olarak eklenir.
    // Eksik/bozuk kaynaklar BadRepos'a dusse de digerleri eklenmeye devam eder.
    func addRepos(_ urls: [String], alertManager: AlertManager, completion: @escaping (Int, Int) -> Void) {
        let existing = Set(RepoList.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) })
        let newUrls = urls
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !existing.contains($0) }
        
        guard !newUrls.isEmpty else {
            DispatchQueue.main.async { completion(0, 0) }
            return
        }
        
        fetchRepos(newUrls) { fetchedResults, errors in
            // Ayni kaynak baska bir islemle eklenmis olabilir; tekrar ekleme.
            let current = Set(self.RepoList)
            let freshResults = fetchedResults.filter { !current.contains($0.url) }
            let freshErrors = errors.filter { !current.contains($0.url) }
            
            self.ReposData = self.ReposData + freshResults
            self.BadRepos = self.BadRepos + freshErrors
            self.RepoList = self.RepoList + freshResults.map { $0.url } + freshErrors.map { $0.url }
            
            let all = (self.ReposData + freshResults).flatMap { $0.data.apps }
            HiddenAppsManager.shared.learnBundleIds(from: all)
            
            completion(freshResults.count, freshErrors.count)
        }
    }
    
    func removeRepos(repoIds: Set<UUID>) {
        for repoId in repoIds {
            if let reposIndex = ReposData.firstIndex(where: { $0.id == repoId }) {
                if let repoListIndex = RepoList.firstIndex(of: ReposData[reposIndex].url) {
                    RepoList.remove(at: repoListIndex)
                }
                ReposData.remove(at: reposIndex)
            }
        }
    }
    
    func removeBadRepos(repoIds: Set<UUID>) {
        for repoId in repoIds {
            if let badReposIndex = BadRepos.firstIndex(where: { $0.id == repoId }) {
                if let repoListIndex = RepoList.firstIndex(of: BadRepos[badReposIndex].url) {
                    RepoList.remove(at: repoListIndex)
                }
                BadRepos.remove(at: badReposIndex)
            }
        }
    }
    
    func fetchRepo(_ repoURL: String, completion: @escaping (Result<Repo, Error>) -> Void) {
        
        var modifiedRepoURL = repoURL
        
        if !repoURL.contains("://") {
            modifiedRepoURL = "https://\(repoURL)"
        }
        
        guard let url = URL(string: modifiedRepoURL) else {
            completion(.failure(URLError(.badURL)))
            return
        }
        
        fetchSession.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(URLError(.unknown)))
                return
            }
            
            do {
                var decodedRepo = try JSONDecoder().decode(Repo.self, from: data)
                
                for index in decodedRepo.apps.indices {
                    let app = decodedRepo.apps[index]
                    
                    if app.downloadURL != nil {
                        let builtVersion = Version(
                            version: app.version ?? "",
                            date: app.versionDate ?? "",
                            localizedDescription: app.localizedDescription ?? "",
                            downloadURL: app.downloadURL ?? "",
                            size: app.size ?? nil
                        )
                        
                        if app.versions == nil {
                            decodedRepo.apps[index].versions = []
                        }
                        
                        decodedRepo.apps[index].versions?.insert(builtVersion, at: 0)
                    }
                }
                
                completion(.success(decodedRepo))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    // Cok sayida kaynak varken ana is parcaciginin ve agin kilitlenmemesi icin
    // en fazla 6 eszamanli istek; JSON cozumleme arka planda, sonuc ana is parcaciginda.
    func fetchRepos(_ repoURLs: [String], completion: @escaping ([RepoMemory], [BadRepoMemory]) -> Void) {
        guard !repoURLs.isEmpty else {
            DispatchQueue.main.async { completion([], []) }
            return
        }
        
        let group = DispatchGroup()
        let concurrency = DispatchSemaphore(value: 6)
        let lock = NSLock()
        var results: [RepoMemory] = []
        var errors: [BadRepoMemory] = []
        
        for rawURL in repoURLs {
            let trimmed = rawURL.trimmingCharacters(in: .whitespacesAndNewlines)
            group.enter()
            workQueue.async {
                concurrency.wait()
                self.fetchRepo(trimmed) { (result: Result<Repo, Error>) in
                    lock.lock()
                    if case .success(let unwrappedResult) = result {
                        results.append(RepoMemory(url: trimmed, data: unwrappedResult))
                    } else {
                        errors.append(BadRepoMemory(url: trimmed))
                    }
                    lock.unlock()
                    concurrency.signal()
                    group.leave()
                }
            }
        }
        
        group.notify(queue: .main) {
            completion(results, errors)
        }
    }
    
    func IsAppInstalled(_ BundleID: String) -> Bool {
        return installedIndex[BundleID] != nil
    }
        
    func IsTrollStoreManaged(_ BundleID: String) -> Bool {
        return installedIndex[BundleID]?.isTrollStore ?? false
    }
    
    func showUpdateButton(version1: String, BundleID: String) -> Int32 {
        guard let installedApp = installedIndex[BundleID] else { return 0 }
        if installedApp.version == version1 {
            return 0
        } else {
            return compareVersions(version1, installedApp.version) ? 1 : 2
        }
    }
    
    // Kurulu surumden daha yeni, cihazinin iOS surumuyle uyumlu bir surum var mi?
    // Gizlenen uygulamalar burada da elenir; boylece tum ekranlar ayni kurali kullanir.
    func isUpdateAvailable(_ app: Application) -> Bool {
        guard let bundleId = app.bundleIdentifier, !bundleId.isEmpty,
              IsAppInstalled(bundleId) else { return false }
        
        let latestVersion: String
        if let versions = app.versions, !versions.isEmpty {
            guard let compatibleIndex = compatibleVersionIndex(versions, appMinOSVersion: app.minOSVersion, appMaxOSVersion: app.maxOSVersion) else { return false }
            
            if shouldCheckStoreCompatibility(for: versions[compatibleIndex], in: versions, selectedIndex: compatibleIndex, appMinOSVersion: app.minOSVersion, appMaxOSVersion: app.maxOSVersion),
               isStoreVersionIncompatible(bundleId) {
                return false
            }
            
            latestVersion = versions[compatibleIndex].version
        } else {
            if isStoreVersionIncompatible(bundleId) { return false }
            latestVersion = app.version ?? ""
        }
        
        guard !latestVersion.isEmpty else { return false }
        return showUpdateButton(version1: latestVersion, BundleID: bundleId) == 1
    }
    
    private func isStoreVersionIncompatible(_ bundleId: String) -> Bool {
        guard let storeMinOS = storeMinimumOS[bundleId], !storeMinOS.isEmpty else { return false }
        return !isVersionCompatible(minOSVersion: storeMinOS, maxOSVersion: nil)
    }
    
    func fetchAppsInRepo(repoInput: Repo, bundleIdInput: String) -> [Application] {
        return repoInput.apps.filter { $0.bundleIdentifier == bundleIdInput }
    }
}
