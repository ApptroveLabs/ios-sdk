//
//  TrackierSDKConfig.swift
//  trackier-ios-sdk
//
//  Created by Prakhar Srivastava on 18/03/21.
//

import Foundation

public class TrackierSDKConfig {
    public static let ENVIRONMENT_PRODUCTION = Constants.ENV_PRODUCTION
    public static let ENV_DEVELOPMENT = Constants.ENV_DEVELOPMENT
    public static let ENV_TESTING = Constants.ENV_TESTING
    
    var appToken: String
    var env: String
    var secretId: String = ""
    var secretKey: String = ""
    var sdkt: String = "ios"
    var sdkVersion: String = Constants.SDK_VERSION
    var region: Region = .NONE
    // AFF-2 Phase 2b (P2b-5b): off by default (AFF2-D4) — the advertiser must explicitly opt in
    // via setClipboardMatchEnabled(true) before trackInstall() will ever read the pasteboard.
    var clipboardMatchEnabled: Bool = false

    private var deeplinkListener: DeepLinkListener? = nil
    
    public init(appToken: String, env: String) {
        self.appToken = appToken
        self.env = env
        if env == TrackierSDKConfig.ENVIRONMENT_PRODUCTION {
            Logger.setLogLevel(level: Logger.LEVEL_ERROR)
        } else {
            Logger.setLogLevel(level: Logger.LEVEL_DEBUG)
        }
    }
    
    public func setAppSecret(secretId: String, secretKey: String) {
        self.secretId = secretId
        self.secretKey = secretKey
    }
    
    func getAppSecretId() -> String {
        return self.secretId
    }
    
    func getAppSecretKey() -> String {
        return self.secretKey
    }
    
    func setLogLevel(level: UInt) {
        Logger.setLogLevel(level: level)
    }
    
    func getSDKType() -> String {
        return self.sdkt
    }
    
    public func setSDKType(sdkType: String) {
        self.sdkt = sdkType
    }
    
    func getSDKVersion() -> String {
        return self.sdkVersion
    }
    
    public func setSDKVersion(sdkVersion: String) {
        self.sdkVersion = sdkVersion
    }
    
    public func setDeeplinkListerner(listener: DeepLinkListener) {
        self.deeplinkListener = listener
    }
    
    public func getDeeplinkListerner() -> DeepLinkListener? {
        return self.deeplinkListener;
    }
    
    public enum Region: String {
        case IN = "in"
        case GLOBAL = "global"
        case NONE = ""
    }
    
    public func setRegion(_ region: Region) {
        self.region = region
    }
    
    func getRegion() -> String {
        return self.region.rawValue
    }

    /**
     * Enables matching an iOS install against a wsid token written to the system pasteboard by
     * web2app-sdk's web-to-app flow (AFF-2 Phase 2b, MATCH-6 candidate source). Default `false`:
     * the host app must call this explicitly to opt in. Independent of, and in addition to, the
     * web property's own `config.pwa.clipboardToken` opt-in — both sides must be enabled for the
     * token to be written and read.
     */
    public func setClipboardMatchEnabled(_ enabled: Bool) {
        self.clipboardMatchEnabled = enabled
    }

    func isClipboardMatchEnabled() -> Bool {
        return self.clipboardMatchEnabled
    }
}
