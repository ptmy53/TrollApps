//
//  Apps.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-15.
//

import Combine
import SwiftUI

struct BundledApp: Identifiable, Hashable {
    let id: String
    var name: String
    var version: String
    var isTrollStore: Bool
    var bundlePath: String = ""
    var icon: UIImage
    
    // Kullanici tarafindan yuklenmis uygulama mi (TrollStore veya App Store)?
    // Sistem uygulamalari (/Applications, /System) listede gosterilmez.
    var isUserApp: Bool {
        if isTrollStore { return true }
        return bundlePath.contains("/Bundle/Application/")
    }
}

private func applicationIconImage() -> Int32 {
    return UIDevice.current.userInterfaceIdiom == .pad ? 8 : 10
}

func GetApps() -> [BundledApp] {
    var apps: [BundledApp] = []
    
    for app in LSApplicationWorkspace().allInstalledApplications() as! [LSApplicationProxy] {
        let appDict = NSDictionary(contentsOfFile: "\(app.bundleURL.path)/Info.plist")
        
        let parentDirectory = app.bundleURL.deletingLastPathComponent()
        let filePath = parentDirectory.appendingPathComponent("_TrollStore")
        let fileExists = FileManager.default.fileExists(atPath: filePath.path)
        
        let bundleID = (appDict?.value(forKey: "CFBundleIdentifier") ?? "Unknown") as! String
        
        
        let icon = UIImage._applicationIconImage(forBundleIdentifier: bundleID, format: applicationIconImage(), scale: UIScreen.main.scale) as! UIImage
        
        
        let bundledApp = BundledApp(
            id: bundleID,
            name: (
                appDict?.value(forKey: "CFBundleDisplayName") ??
                appDict?.value(forKey: "CFBundleName") ??
                appDict?.value(forKey: "CFBundleExecutable") ??
                "Unknown"
            ) as! String,
            version: (
                appDict?.value(forKey: "CFBundleShortVersionString") ??
                "Unknown"
            ) as! String,
            isTrollStore: fileExists,
            bundlePath: app.bundleURL.path,
            icon: icon
        )
        
        
        
        apps.append(bundledApp)
    }
    
    return apps
}

func OpenApp(_ BundleID: String) {
    guard let obj = objc_getClass("LSApplicationWorkspace") as? NSObject else { return }
    let workspace = obj.perform(Selector(("defaultWorkspace")))?.takeUnretainedValue() as? NSObject
    workspace?.perform(Selector(("openApplicationWithBundleID:")), with: BundleID)
}

// MARK: - App Store surum kontrolu
// Telefondaki kullanicı uygulamalarin App Store'daki guncel surumunu sorgular.
// Boylece TrollApps depolarinda olmayan uygulamalarin da guncellemesi olup
// olmadigi gorulur ve App Store sayfasindan guncellenebilir.
struct AppStoreInfo: Codable, Equatable {
    // Bos string: uygulama App Store'da bulunamadi.
    let version: String
    let trackViewUrl: String?
    let epoch: Double
}

final class AppStoreUpdateChecker: ObservableObject {
    static let shared = AppStoreUpdateChecker()

    @Published private(set) var infos: [String: AppStoreInfo] = [:]
    @Published private(set) var isChecking = false

    private let cacheKey = "appStoreInfoCache"
    private let ttl: TimeInterval = 12 * 60 * 60
    private var inFlight = Set<String>()
    private let workQueue = DispatchQueue(label: "com.trollapps.appstore", qos: .utility)
    private var lastPublish = Date.distantPast

    private init() {
        loadFromCache()
    }

    private func loadFromCache() {
        guard let data = UserDefaults.standard.data(forKey: cacheKey),
              let decoded = try? JSONDecoder().decode([String: AppStoreInfo].self, from: data) else { return }
        let now = Date().timeIntervalSince1970
        infos = decoded.filter { now - $0.value.epoch < ttl }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(infos) {
            UserDefaults.standard.set(data, forKey: cacheKey)
        }
    }

    // Verilen bundle id'lerden onbellegi bayat olanlari arka planda sorgular.
    func refresh(bundleIDs: [String]) {
        let now = Date().timeIntervalSince1970
        var todo: [String] = []
        for id in Set(bundleIDs) where !id.isEmpty {
            if let cached = infos[id], now - cached.epoch < ttl { continue }
            if inFlight.contains(id) { continue }
            todo.append(id)
        }
        guard !todo.isEmpty else { return }

        for id in todo { inFlight.insert(id) }
        DispatchQueue.main.async { [weak self] in
            self?.isChecking = true
        }

        let group = DispatchGroup()
        let semaphore = DispatchSemaphore(value: 4)
        let lock = NSLock()
        var fetched: [String: AppStoreInfo] = [:]

        for id in todo {
            group.enter()
            workQueue.async {
                semaphore.wait()
                self.lookup(bundleID: id) { info in
                    lock.lock()
                    fetched[id] = info
                    lock.unlock()
                    semaphore.signal()
                    group.leave()
                }
            }
        }

        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            for (id, info) in fetched {
                self.infos[id] = info
                self.inFlight.remove(id)
            }
            self.isChecking = false
            self.persist()
        }
    }

    private func lookup(bundleID: String, completion: @escaping (AppStoreInfo) -> Void) {
        let region: String
        if #available(iOS 16.0, *) {
            region = Locale.current.region?.identifier ?? "US"
        } else {
            region = Locale.current.regionCode ?? "US"
        }
        let encoded = bundleID.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? bundleID
        guard let url = URL(string: "https://itunes.apple.com/lookup?bundleId=\(encoded)&country=\(region.lowercased())&entity=software") else {
            completion(AppStoreInfo(version: "", trackViewUrl: nil, epoch: Date().timeIntervalSince1970))
            return
        }
        let now = Date().timeIntervalSince1970
        URLSession.shared.dataTask(with: url) { data, _, error in
            guard error == nil, let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let results = json["results"] as? [[String: Any]] else {
                // Ag hatasi: sonucu bos yazma, sonraki acilista tekrar dene.
                completion(AppStoreInfo(version: "?", trackViewUrl: nil, epoch: 0))
                return
            }
            if let first = results.first,
               let version = first["version"] as? String, !version.isEmpty {
                completion(AppStoreInfo(version: version,
                                        trackViewUrl: first["trackViewUrl"] as? String,
                                        epoch: now))
            } else {
                // App Store'da yok (ornek: TrollStore IPA'lari).
                completion(AppStoreInfo(version: "", trackViewUrl: nil, epoch: now))
            }
        }.resume()
    }
}

func clearTmpFolder() {
    let TempFolderURL = URL(fileURLWithPath: "/var/mobile/.TrollApps/tmp/")
    let TempPathURL = TempFolderURL
    
    do {
        if FileManager.default.fileExists(atPath: TempPathURL.path) {
            try FileManager.default.removeItem(at: TempPathURL)
            print("Successfully deleted /tmp/ folder.")
        } else {
            print("/tmp/ folder does not exist.")
        }
    } catch {
        print("Error deleting /tmp/ folder: \(error.localizedDescription)")
    }
}
