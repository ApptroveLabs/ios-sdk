//
//  AppTroveSDK.swift
//  apptrove-ios-sdk
//
//  Created by Prakhar Srivastava on 18/03/21.
//

import Foundation
import os
import StoreKit
import Alamofire

public enum AppTroveCoarseValue: String {
    case low = "low"
    case medium = "medium"
    case high = "high"
}

public class AppTroveSDK {
    private var isInitialized = false
    private var instance = AppTroveSDKInstance()
    public static var config: AppTroveSDKConfig!
    var appToken: String = ""
    
    static let shared = AppTroveSDK()
    
    private init() {}
    
    public static func initialize(config: AppTroveSDKConfig) {
        if (shared.isInitialized) {
            Logger.warning(message: "SDK Already initialized!")
            return
        }
        shared.isInitialized = true
        Logger.info(message: "AppTrove SDK \(Constants.SDK_VERSION) initialized")
        shared.appToken = config.appToken
        self.config = config    
        shared.instance.initialize(config: config)
    }

    public static func isEnabled() -> Bool {
        return shared.instance.isEnabled
    }

    public static func setEnabled(value : Bool) {
        shared.instance.isEnabled = value
    }
   
    public static func trackEvent(event: AppTroveEvent) {
        if (!shared.isInitialized) {
            Logger.warning(message: "SDK Not Initialized")
            return
        }
        if (!isEnabled()) {
            Logger.warning(message: "SDK Disabled")
            return
        }
        shared.instance.trackEvent(event: event)
    }
    
    public static func trackSession() {
        if #available(iOS 13.0, *) {
            shared.instance.trackSession()
        }
    }
    
    public static func setMinSessionDuration(val: UInt64) {
        if val > 0 {
            shared.instance.minSessionDuration = Int64(val)
        }
    }
    
    public static func setUserID(userId: String) {
        shared.instance.customerId = userId
    }
    
    public static func setUserEmail(userEmail: String) {
        shared.instance.customerEmail = userEmail
    }
    
    public static func setUserAdditionalDetails(userAdditionalDetails: Dictionary<String, Any>) {
        shared.instance.customerOptionals = userAdditionalDetails
    }

    public static func trackAsOrganic(organic: Bool) {
        shared.instance.organic = organic
    }
    
    public static func setUserPhone(userPhone: String) {
        shared.instance.customerPhone = userPhone
    }
    
    public static func setUserName(userName: String) {
        shared.instance.customerName = userName
    }
    
    public static func getAppTroveId() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_INSTALL_ID)
    }
   
    public static func isAppTroveIdReady() -> Bool {
        if (!shared.isInitialized) {
            return false
        }
        return shared.instance.isInstallIdConfirmed()
    }
    
    public static func setDeviceToken(deviceToken: String) {
        let getCacheToken = CacheManager.getString(key: Constants.SHARED_PREF_DEVICE_TOKEN)
        if (!getCacheToken.elementsEqual(deviceToken)) {
            shared.instance.deviceToken = deviceToken
            shared.instance.deviceTokenApns()
            CacheManager.setString(key: Constants.SHARED_PREF_DEVICE_TOKEN, value: deviceToken)
        }
    }
    
    public static func updatePostbackConversion(
        _ conversionValue: Int,
        coarseValue: AppTroveCoarseValue? = nil,
        lockWindow: Bool? = nil,
        completion: ((Error?) -> Void)? = nil
    ) {
        if (!shared.isInitialized) {
            Logger.warning(message: "SDK Not Initialized")
            completion?(NSError(domain: "AppTrove", code: -1, userInfo: [NSLocalizedDescriptionKey: "SDK Not Initialized"]))
            return
        }
        if (!isEnabled()) {
            Logger.warning(message: "SDK Disabled")
            completion?(NSError(domain: "AppTrove", code: -1, userInfo: [NSLocalizedDescriptionKey: "SDK Disabled"]))
            return
        }
        shared.instance.updatePostbackConversion(conversionValue, coarseValue: coarseValue, lockWindow: lockWindow, completion: completion)
    }
    
    public static func waitForATTUserAuthorization(timeoutInterval: Int) {
        shared.instance.timeoutInterval = timeoutInterval
    }
    
    public static func getAd() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_AD)
    }
    
    public static func getAdID() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_ADID)
    }
    
    public static func getCampaign() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_CAMPAIGN)
    }
    
    public static func getCampaignID() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_CAMPAIGNID)
    }
    
    public static func getAdSet() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_ADSET)
    }
    
    public static func getAdSetID() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_ADSETID)
    }
    
    public static func getChannel() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_CHANNEL)
    }
    
    public static func getP1() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_P1)
    }
    
    public static func getP2() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_P2)
    }
    
    public static func getP3() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_P3)
    }
    
    public static func getP4() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_P4)
    }
    
    public static func getP5() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_P5)
    }
    
    public static func getClickId() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_CLICKID)
    }
    
    public static func getDlv() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_DLV)
    }
    
    public static func getPid() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_PID)
    }
    
    public static func getIsRetargeting() -> String {
        return CacheManager.getString(key: Constants.SHARED_PREF_ISRETARGETING)
    }
    
    public static func updateAppleAdsToken(token: String) {
        shared.instance.appleAdsToken = token
    }
    
    public enum Gender {
        case MALE
        case FEMALE
        case OTHERS
    }
    
    public static func setGender(gender: Gender) {
        shared.instance.gender = String(describing: gender)
    }
    
    public static func setDOB(dob: String) {
        shared.instance.dob = dob
    }

    public static func sendAPNToken(token: String) {
        if (!shared.isInitialized) {
            Logger.warning(message: "SDK Not Initialized")
            return
        }
        if (!isEnabled()) {
            Logger.warning(message: "SDK Disabled")
            return
        }
        shared.instance.sendAPNToken(token: token)
    }
    
    public static func parseDeepLink(uri: String?) {
        if #available(iOS 13.0, *) {
            shared.instance.parseDeepLink(uri: uri)
        } else {
            // Fallback on earlier versions
        }
    }
    
    public static func getAppToken() -> String {
        return shared.appToken
    }
    
    @available(iOS 13.0, *)
    public static func createDynamicLink(
        dynamicLink: DynamicLink,
        onSuccess: @escaping (String) -> Void,
        onFailure: @escaping (String) -> Void
    ) {
        Task {
            let response = await shared.instance.createDynamicLink(dynamicLink: dynamicLink)
            if response.success, let link = response.data?.link {
                onSuccess(link)
            } else {
                let errorMessage = response.error?.message ?? response.message ?? "Unknown error"
                onFailure(errorMessage)
            }
        }
    }
    
    @available(iOS 13.0, *)
    public static func resolveDeeplinkUrl(
        inputUrl: String,
        completion: @escaping (Result<DlData, Error>) -> Void
    ) {
        let device = DeviceInfo()
        let appVersion = device.buildInfo?["CFBundleShortVersionString"] as? String ?? ""

        let body: [String: Any] = [
            "url": inputUrl,
            "os": "ios",
            "osv": UIDevice.current.systemVersion,
            "sdkv": Constants.SDK_VERSION,
            "apv": appVersion,
            "insId": AppTroveSDK.getAppTroveId().lowercased(),
            "appKey": AppTroveSDK.getAppToken()
        ]
        SSLPinning.session.request(
            "https://sdkr.apptrove.io/dl/resolver",
            method: .post,
            parameters: body,
            encoding: JSONEncoding.default,
            headers: APIManager.headers
        )
        .validate()
        .responseDecodable(of: InstallResponse.self) { response in
            switch response.result {
            case .success(let installResponse):
                if let data = installResponse.data {
                    completion(.success(data))
                } else {
                    let error = NSError(
                        domain: "DeeplinkResolver",
                        code: 1001,
                        userInfo: [NSLocalizedDescriptionKey: "No data found in response"]
                    )
                    completion(.failure(error))
                }

            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    @available(iOS 13.0.0, *)
    public static func subscribeAttributionlink() {
        do {
            shared.instance.subscribeDeepLinkData()
        } catch {
            //try await APIManager.doWorkDeeplinkresolver(workRequest: wrkRequest)
        }
    }
}
