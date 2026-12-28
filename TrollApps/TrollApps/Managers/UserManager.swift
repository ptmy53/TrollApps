//
//  UserManager.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-15.
//

import SwiftUI

class UserSettings: ObservableObject {
    @AppStorage("reduced_motion") var reducedMotion : Bool = true
    @AppStorage("blur_strength") var blurStrength: Double = 10
    @AppStorage("compact_repo_view") var compactRepoView: Bool = false
    @AppStorage("lang") var lang : String = ""
    @AppStorage("add_repo_keyboard_type") var addRepoKeyboardType : UIKeyboardType = .URL
    @AppStorage("has_seen_discord") var hasSeenDiscord : Bool = false
    @AppStorage("skip_install_prompt") var skipInstallPrompt : Bool = true
    // Encore Lite ile iOS 27 uygulamalari iOS 16'ya kurulabildigi icin iOS
    // surum kisitlamasini (repo min/max OS ve IPA MinimumOSVersion) devre disi birakir.
    @AppStorage("bypass_ios_version") var bypassIOSVersion : Bool = false
}
