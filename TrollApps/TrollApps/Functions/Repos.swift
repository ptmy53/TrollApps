//
//  Repos.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-15.
//

import Foundation
import Combine

func reposEncode(reposUrl: [String]) -> String {
    let repoUrlString = reposUrl.map { ($0) }.joined(separator: ",")
    
    if let data = repoUrlString.data(using: .utf8) {
        return "repo[" + data.base64EncodedString() + "]"
    }
    
    return ""
}

// "repo[base64]" bicimindeki paketi icindeki URL listesine ayirir.
// Girdi boyle bir paket degilse nil dondurur.
func decodeRepoBundle(_ input: String) -> [String]? {
    let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed.hasPrefix("repo["), trimmed.hasSuffix("]") else { return nil }
    let base64 = String(trimmed.dropFirst(5).dropLast())
    guard let data = Data(base64Encoded: base64),
          let decoded = String(data: data, encoding: .utf8) else { return nil }
    return decoded.components(separatedBy: ",")
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
}

// Tek bir kaynak girdisini normalize eder; gecerli degilse nil.
func normalizeRepoURL(_ raw: String) -> String? {
    var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !value.isEmpty else { return nil }
    if decodeRepoBundle(value) != nil { return value }
    if !value.contains("://") {
        value = "https://" + value
    }
    guard let url = URL(string: value),
          let scheme = url.scheme?.lowercased(),
          scheme == "http" || scheme == "https",
          let host = url.host, host.contains(".") else { return nil }
    return value
}

// Kullanicinin yapistirdigi cok satirli / virgul / bosluk ayrimli metni
// ayri ayri kaynak URL'lerine cevirir. "repo[...]" paketleri de acilir.
// Tekrarlananlar korunur sirayla elenir.
func parseSourceURLs(from text: String) -> [String] {
    let separators = CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: ","))
    let rawTokens = text.components(separatedBy: separators)
    var result: [String] = []
    var seen = Set<String>()
    
    for token in rawTokens {
        let candidates: [String]
        if let bundle = decodeRepoBundle(token) {
            candidates = bundle
        } else {
            candidates = [token]
        }
        for candidate in candidates {
            guard let normalized = normalizeRepoURL(candidate) else { continue }
            let key = normalized.lowercased()
            if seen.contains(key) { continue }
            seen.insert(key)
            result.append(normalized)
        }
    }
    return result
}

// Surum 1, surum 2'den BUYUKSE true doner. Esit surumlerde (ornek: "2.10" ve
// "2.10", "1.0" ve "1.0.0") false doner; boylece esit surumlerde guncelleme
// dugmesi aktif olmaz.
func compareVersions(_ version1: String, _ version2: String) -> Bool {
    let components1 = version1.trimmingCharacters(in: .whitespacesAndNewlines)
        .components(separatedBy: CharacterSet(charactersIn: "."))
    let components2 = version2.trimmingCharacters(in: .whitespacesAndNewlines)
        .components(separatedBy: CharacterSet(charactersIn: "."))
    let count = max(components1.count, components2.count)
    
    for index in 0..<count {
        let raw1 = index < components1.count ? components1[index] : "0"
        let raw2 = index < components2.count ? components2[index] : "0"
        if let number1 = Int(raw1), let number2 = Int(raw2) {
            if number1 != number2 {
                return number1 > number2
            }
        } else {
            let trimmed1 = raw1.trimmingCharacters(in: .whitespaces)
            let trimmed2 = raw2.trimmingCharacters(in: .whitespaces)
            if trimmed1 != trimmed2 {
                return trimmed1 > trimmed2
            }
        }
    }
    
    // Esit surumler: daha buyuk degil.
    return false
}

// Cihazin su an calistigi iOS surumunu "major.minor.patch" biciminde dondurur.
func currentOSVersionString() -> String {
    let version = ProcessInfo.processInfo.operatingSystemVersion
    return "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
}

// Iki surum dizesini ayni bilesen sayisina getirir (eksikleri 0 ile doldurur),
// boylece compareVersions'in "esit uzunluk" varsayimi bozulmaz.
private func paddedVersion(_ version: String, componentCount: Int) -> String {
    var components = version.components(separatedBy: CharacterSet(charactersIn: "."))
    while components.count < componentCount {
        components.append("0")
    }
    return components.joined(separator: ".")
}

// Cihazin iOS surumu verilen min/max araligina uyuyor mu?
// nil veya bos degerler "kisitlama yok" olarak kabul edilir.
func isVersionCompatible(minOSVersion: String?, maxOSVersion: String?, deviceVersion: String = currentOSVersionString()) -> Bool {
    // Ayarlardaki "iOS surum kisitlamasini yok say (Encore Lite)" acikken
    // tum surum sinirlari yok sayilir; iOS 27 uygulamalari iOS 16'ya kurulabilir.
    if UserDefaults.standard.bool(forKey: "bypass_ios_version") {
        return true
    }
    let minVersion = (minOSVersion ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    let maxVersion = (maxOSVersion ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    let device = deviceVersion.trimmingCharacters(in: .whitespacesAndNewlines)

    guard !device.isEmpty else { return true }

    let componentCount = [minVersion, maxVersion, device].reduce(3) { max($0, $1.components(separatedBy: CharacterSet(charactersIn: ".")).count) }

    // Cihaz surumu min'den kucuk olmamali (esitlik uyumludur).
    if !minVersion.isEmpty {
        let devicePadded = paddedVersion(device, componentCount: componentCount)
        let minPadded = paddedVersion(minVersion, componentCount: componentCount)
        if !(devicePadded == minPadded || compareVersions(devicePadded, minPadded)) {
            return false
        }
    }

    // Max varsa cihaz surumu max'i asmamali (esitlik uyumludur).
    if !maxVersion.isEmpty {
        let devicePadded = paddedVersion(device, componentCount: componentCount)
        let maxPadded = paddedVersion(maxVersion, componentCount: componentCount)
        if !(devicePadded == maxPadded || compareVersions(maxPadded, devicePadded)) {
            return false
        }
    }

    return true
}

// Bos/nil sinir "kisitlama yok" demektir.
private func hasOSBound(_ value: String?) -> Bool {
    return !(value ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

// Bir surumun iOS sinirlarinin cozulmus halini dondurur. Oncelik sirasi:
// 1) surumun kendi sinirlari, 2) versions icinde ayni "version" dizesine sahip ve
// en az bir dolu siniri olan ilk kayit (repolarin uygulama duzeyinde ekledigi kopya),
// 3) uygulama duzeyindeki sinirlar, 4) hicbir kisitlama yok.
func resolvedOSBounds(for version: Version, in versions: [Version]?, appMinOSVersion: String?, appMaxOSVersion: String?) -> (minOSVersion: String?, maxOSVersion: String?) {
    if hasOSBound(version.minOSVersion) || hasOSBound(version.maxOSVersion) {
        return (version.minOSVersion, version.maxOSVersion)
    }

    if let twin = versions?.first(where: { $0.version == version.version && (hasOSBound($0.minOSVersion) || hasOSBound($0.maxOSVersion)) }) {
        return (twin.minOSVersion, twin.maxOSVersion)
    }

    if hasOSBound(appMinOSVersion) || hasOSBound(appMaxOSVersion) {
        return (appMinOSVersion, appMaxOSVersion)
    }

    return (nil, nil)
}

// Tek bir surumun, cozulmus sinirlarina gore cihazin iOS surumuyle uyumlu olup olmadigi.
func isVersionCompatible(version: Version, in versions: [Version]?, appMinOSVersion: String?, appMaxOSVersion: String?, deviceVersion: String = currentOSVersionString()) -> Bool {
    let bounds = resolvedOSBounds(for: version, in: versions, appMinOSVersion: appMinOSVersion, appMaxOSVersion: appMaxOSVersion)
    return isVersionCompatible(minOSVersion: bounds.minOSVersion, maxOSVersion: bounds.maxOSVersion, deviceVersion: deviceVersion)
}

// Yeniden eskiye sirali surum listesinde (dizi en yeni once) cihazin iOS surumuyle
// uyumlu ilk (yani en yeni) surumun indeksini dondurur. Uyumlu surum yoksa nil.
// Twin (ayni surum numarali) sinirlari tek pass'te onhesaplar; boylece uzun
// surum listelerinde O(n^2) yerine O(n) calisir ve listeler donmaz.
func compatibleVersionIndex(_ versions: [Version]?, appMinOSVersion: String? = nil, appMaxOSVersion: String? = nil, deviceVersion: String = currentOSVersionString()) -> Int? {
    guard let versions = versions else { return nil }

    var twinBounds: [String: (String?, String?)] = [:]
    for version in versions where hasOSBound(version.minOSVersion) || hasOSBound(version.maxOSVersion) {
        if twinBounds[version.version] == nil {
            twinBounds[version.version] = (version.minOSVersion, version.maxOSVersion)
        }
    }

    for (index, version) in versions.enumerated() {
        var bounds = (version.minOSVersion, version.maxOSVersion)
        if !hasOSBound(bounds.0) && !hasOSBound(bounds.1),
           let twin = twinBounds[version.version] {
            bounds = twin
        }
        if !hasOSBound(bounds.0) && !hasOSBound(bounds.1) {
            bounds = (appMinOSVersion, appMaxOSVersion)
        }
        if isVersionCompatible(minOSVersion: bounds.0, maxOSVersion: bounds.1, deviceVersion: deviceVersion) {
            return index
        }
    }

    return nil
}

// App Store'un minimum iOS degeri, repo o surum icin hicbir sinir bildirmediginde ve
// surum listenin en yenisi seciliyken dikkate alinir. Repo bir sinir bildiriyorsa
// (ya da uyumlu daha eski bir surume dusulduyse) repo verisi kesindir.
func shouldCheckStoreCompatibility(for version: Version, in versions: [Version]?, selectedIndex: Int, appMinOSVersion: String?, appMaxOSVersion: String?) -> Bool {
    // App Store uyumluluk kontrolu kapatildi: App Store'un "minimum iOS" degeri
    // repodaki surum icin gecerli degildi; guncellemeler gorunup hemen
    // kayboluyordu. Artik yalnizca repo sinirlari ve indirilen IPA'nin
    // MinimumOSVersion kontrolu kullanilir.
    return false
}

// URL/anahtar tabanli kararli UUID: ayni kaynak ve uygulama her taramada ayni
// kimligi alir; boylece SwiftUI listeleri bastan cizilmez, donma olmaz.
func stableUUID(for key: String) -> UUID {
    var h1: UInt64 = 14695981039346656037
    var h2: UInt64 = 1099511628211
    for byte in key.utf8 {
        h1 = (h1 ^ UInt64(byte)) &* 1099511628211
        h2 = (h2 &+ UInt64(byte)) &* 14695981039346656037
        h2 ^= (h2 >> 29)
    }
    var bytes = [UInt8](repeating: 0, count: 16)
    for i in 0..<8 {
        bytes[i] = UInt8((h1 >> (8 * UInt64(i))) & 0xff)
        bytes[8 + i] = UInt8((h2 >> (8 * UInt64(i))) & 0xff)
    }
    bytes[6] = (bytes[6] & 0x0f) | 0x40
    bytes[8] = (bytes[8] & 0x3f) | 0x80
    return UUID(uuid: (bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
                       bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]))
}

// MARK: - Gizlenen uygulamalar (isim + bundle id)
// Kayitlar isim ve bundle id ciftini birlikte tutar. Guncelleme uygulamanin
// adini degistirse bile bundle id sayesinde gizli kalir; ayni isme sahip tum
// kopyalar birlikte gizlenir. Eski surumun yalnizca isim tutan
// "hiddenAppNames" kayitlari ilk acilista otomatik olarak tasinir.
struct HiddenAppEntry: Codable, Equatable {
    let name: String
    let bundleId: String?
}

private func normalizeAppKey(_ value: String) -> String {
    return value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
}

final class HiddenAppsManager: ObservableObject {
    static let shared = HiddenAppsManager()

    private static let entriesKey = "hiddenAppEntries"
    private static let legacyNamesKey = "hiddenAppNames"

    @Published private(set) var entries: [HiddenAppEntry] {
        didSet { rebuildIndex() }
    }

    // O(1) gizli kontrolu: her liste satirinda tum kayitlari taramak yerine
    // bu kumeler kullanilir (uzun listelerde donmayi onler).
    private var hiddenNames: Set<String> = []
    private var hiddenIds: Set<String> = []

    private init() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: HiddenAppsManager.entriesKey),
           let decoded = try? JSONDecoder().decode([HiddenAppEntry].self, from: data) {
            entries = decoded
        } else {
            // Eski surumden (yalnizca isim) tasima.
            let legacy = defaults.stringArray(forKey: HiddenAppsManager.legacyNamesKey) ?? []
            entries = legacy.map { HiddenAppEntry(name: $0, bundleId: nil) }
            if !legacy.isEmpty {
                persist()
            }
        }
        rebuildIndex()
    }

    private func rebuildIndex() {
        var names = Set<String>()
        var ids = Set<String>()
        for entry in entries {
            let normalizedName = normalizeAppKey(entry.name)
            if !normalizedName.isEmpty { names.insert(normalizedName) }
            if let bundleId = entry.bundleId {
                let normalizedId = normalizeAppKey(bundleId)
                if !normalizedId.isEmpty { ids.insert(normalizedId) }
            }
        }
        hiddenNames = names
        hiddenIds = ids
    }

    // Gizli ekraninda gosterilecek tekil isimler (kayit sirasi korunur).
    var names: [String] {
        var seen = Set<String>()
        var result: [String] = []
        for entry in entries where !seen.contains(normalizeAppKey(entry.name)) {
            seen.insert(normalizeAppKey(entry.name))
            result.append(entry.name)
        }
        return result
    }

    // Isim eslesirse veya bundle id eslesirse uygulama gizlidir (buyuk/kucuk harf duyarsiz).
    func isHidden(_ name: String, bundleId: String? = nil) -> Bool {
        if hiddenNames.contains(normalizeAppKey(name)) { return true }
        if let id = bundleId, hiddenIds.contains(normalizeAppKey(id)) {
            return true
        }
        return false
    }

    func hide(name: String, bundleId: String? = nil) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let id = (bundleId ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty || !id.isEmpty else { return }

        let key = normalizeAppKey(trimmed)
        let idKey = normalizeAppKey(id)

        var updated = entries
        // Ayni isim / ayni bundle id icin tekrar kayit olusturma.
        if let index = updated.firstIndex(where: {
            (!key.isEmpty && normalizeAppKey($0.name) == key) ||
            (!idKey.isEmpty && ($0.bundleId.map { normalizeAppKey($0) == idKey } ?? false))
        }) {
            let existing = updated[index]
            if !idKey.isEmpty && existing.bundleId != id {
                updated[index] = HiddenAppEntry(name: id.isEmpty ? existing.name : trimmed, bundleId: id)
            }
        } else {
            updated.append(HiddenAppEntry(name: trimmed.isEmpty ? (id) : trimmed,
                                          bundleId: id.isEmpty ? nil : id))
        }

        if updated != entries {
            publish(updated)
        }
    }

    // Repo iceriginden gizli isimlerin bundle id'lerini ogrenir. Boylece
    // uygulama guncellemeyle adini degistirse bile gizli kalir. Eski surumden
    // tasinan isim-only kayitlar ilk taramada tamamlanir.
    // Tum repolar tek pass'te taranir; ic ice dongu yoktur.
    func learnBundleIds(from apps: [Application]) {
        guard !entries.isEmpty else { return }

        var idsByName: [String: String] = [:]
        var nameById: [String: String] = [:]
        for app in apps {
            let nameKey = normalizeAppKey(app.name)
            if let id = app.bundleIdentifier, !id.isEmpty {
                let idKey = normalizeAppKey(id)
                if idsByName[nameKey] == nil { idsByName[nameKey] = id }
                if nameById[idKey] == nil { nameById[idKey] = app.name }
            }
        }

        var updated = entries
        var changed = false
        for (index, entry) in updated.enumerated() {
            let nameKey = normalizeAppKey(entry.name)
            let idKey = entry.bundleId.map { normalizeAppKey($0) } ?? ""
            // Isimden bundle id ogren.
            if (entry.bundleId ?? "").isEmpty, let learnedId = idsByName[nameKey] {
                updated[index] = HiddenAppEntry(name: entry.name, bundleId: learnedId)
                changed = true
                continue
            }
            // Bundle id'den güncel ismi ogren (uygulama adini degistirdiyse).
            if !idKey.isEmpty, let learnedName = nameById[idKey],
               normalizeAppKey(learnedName) != nameKey {
                updated[index] = HiddenAppEntry(name: learnedName, bundleId: entry.bundleId)
                changed = true
            }
        }

        if changed {
            publish(updated)
        }
    }

    // Bu isimdeki ve/veya bundle id'deki tum kayitlari geri getirir.
    func unhide(name: String, bundleId: String? = nil) {
        let key = normalizeAppKey(name)
        let idKey = bundleId.map { normalizeAppKey($0) } ?? ""
        let before = entries.count
        let updated = entries.filter { entry in
            if !key.isEmpty && normalizeAppKey(entry.name) == key { return false }
            if !idKey.isEmpty, let stored = entry.bundleId, normalizeAppKey(stored) == idKey { return false }
            return true
        }
        if updated.count != before {
            publish(updated)
        }
    }

    func unhideAll() {
        guard !entries.isEmpty else { return }
        publish([])
    }

    private func publish(_ updated: [HiddenAppEntry]) {
        let apply = {
            self.entries = updated
            self.persist()
        }
        if Thread.isMainThread {
            apply()
        } else {
            DispatchQueue.main.async(execute: apply)
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: HiddenAppsManager.entriesKey)
        }
        // Eski anahtar da guncel tutulur (geriye uyumluluk).
        UserDefaults.standard.set(names, forKey: HiddenAppsManager.legacyNamesKey)
    }
}

// MARK: - Yenilikler akisi (olay kaydi)
// Her tarama, paketlerin surumunu onceki taramanin surumuyle karsilastirir.
// Surumu degisenler "guncellendi", ilk kez gorulenler "eklendi" olayi olarak
// kaydedilir. Ilk tarama yalnizca baz (baseline) olusturur; boylece ilk
// kurulumda butun repolar "yeni" gibi listelenmez. Olayin zaman damgasi
// tarama anidir; Yenilikler ekrani bu damgaya gore saat gruplari olusturur
// (en yeni grup en ustte, onceki gruplar altinda).
struct NewsEvent: Codable, Identifiable, Equatable {
    let bundleId: String
    let version: String
    let name: String
    let repoName: String
    // Olayin bulundugu taramanin zamani. Ayni taramadaki olaylar ayni degeri
    // tasir; ekran bunlari tek bir saat grubunda toplar.
    let scanEpoch: Double
    // "updated" veya "added".
    let kind: String

    var id: String { bundleId + "|" + String(scanEpoch) + "|" + version }
    var isUpdate: Bool { kind == "updated" }
}

final class NewAppsManager: ObservableObject {
    static let shared = NewAppsManager()

    private static let versionsKey = "newAppVersions"
    private static let eventsKey = "newsEvents"
    private static let lastScanKey = "newsLastScan"
    private static let maxEvents = 500
    private static let maxVersions = 8000

    // Surum karsilastirmasi icin son gorulen surumler (bundle id -> surum).
    private var versions: [String: String] = [:]

    // Taranan degisikliklerin kalici kaydi; ekran bunlari gruplar.
    @Published private(set) var events: [NewsEvent]

    // Son taramanin zamani. Ayni anda yeniden tarama yapilirken bekleme
    // gostergesinin ne zaman kapanacagini anlamak icin kullanilir.
    @Published private(set) var lastScan: Double

    private init() {
        let defaults = UserDefaults.standard
        versions = defaults.dictionary(forKey: NewAppsManager.versionsKey) as? [String: String] ?? [:]
        lastScan = defaults.double(forKey: NewAppsManager.lastScanKey)

        if let data = defaults.data(forKey: NewAppsManager.eventsKey),
           let decoded = try? JSONDecoder().decode([NewsEvent].self, from: data) {
            events = decoded
        } else {
            events = []
        }
    }

    // Repolari tarar. Ilk tarama yalnizca baz olusturur; sonraki taramalarda
    // surumu degisen her paket bir "guncellendi", ilk kez gorulen her paket
    // bir "eklendi" olayi uretir. Degisiklik yoksa olay yazilmaz.
    func scan(_ repos: [RepoMemory]) {
        let now = Date().timeIntervalSince1970
        // Baz henuz kurulmadiysa (ilk tarama) olay uretme.
        let isBaseline = versions.isEmpty

        var nextVersions = versions
        var nextEvents = events
        var versionsChanged = false

        // Ayni paket birden fazla depoda bulunabilir. Paket basina tek kayit
        // tutulur (ilk tanim esastir); aksi halde depolardaki farkli surumler
        // her taramada sahte "guncellendi" olayi uretirdi.
        var discovered: [String: (name: String, repoName: String, version: String)] = [:]
        for repo in repos {
            let repoName = repo.data.name ?? "UNNAMED_REPO"
            for app in repo.data.apps {
                guard let id = app.bundleIdentifier, !id.isEmpty else { continue }
                let version = app.version ?? ""
                if let existing = discovered[id] {
                    if existing.version.isEmpty && !version.isEmpty {
                        discovered[id] = (name: app.name, repoName: repoName, version: version)
                    }
                } else {
                    discovered[id] = (name: app.name, repoName: repoName, version: version)
                }
            }
        }

        let seenIds = Set(discovered.keys)

        for (id, info) in discovered {
            let version = info.version

            if let previous = nextVersions[id] {
                // Surum ayni: yeni bir sey yok.
                guard !version.isEmpty, version != previous else { continue }
                nextVersions[id] = version
                versionsChanged = true
                if !isBaseline {
                    nextEvents.append(NewsEvent(bundleId: id,
                                                version: version,
                                                name: info.name,
                                                repoName: info.repoName,
                                                scanEpoch: now,
                                                kind: "updated"))
                }
            } else {
                // Bu paket ilk kez goruluyor.
                nextVersions[id] = version
                versionsChanged = true
                if !isBaseline {
                    nextEvents.append(NewsEvent(bundleId: id,
                                                version: version,
                                                name: info.name,
                                                repoName: info.repoName,
                                                scanEpoch: now,
                                                kind: "added"))
                }
            }
        }

        lastScan = now
        UserDefaults.standard.set(now, forKey: NewAppsManager.lastScanKey)

        // Surum sozlugu asiri buyumesin: son taramada gorulenler oncelikli.
        if nextVersions.count > NewAppsManager.maxVersions {
            nextVersions = nextVersions.filter { seenIds.contains($0.key) }
        }

        if versionsChanged {
            versions = nextVersions
            UserDefaults.standard.set(versions, forKey: NewAppsManager.versionsKey)
        }

        guard nextEvents.count != events.count else { return }

        // Olay gecmisi buyumesin: en yeni kayitlari tut.
        if nextEvents.count > NewAppsManager.maxEvents {
            nextEvents = Array(nextEvents.suffix(NewAppsManager.maxEvents))
        }

        events = nextEvents
        if let data = try? JSONEncoder().encode(nextEvents) {
            UserDefaults.standard.set(data, forKey: NewAppsManager.eventsKey)
        }
    }
}
