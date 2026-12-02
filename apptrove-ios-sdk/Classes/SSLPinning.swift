//
//  SSLPinning.swift
//  apptrove-ios-sdk
//
//  SSL certificate pinning (APTV-5140).
//

import Foundation
import Security
import CommonCrypto
import Alamofire

/// SSL pinning: only trust *.apptrove.io certificate chains that include one of these
/// Let's Encrypt root keys. Roots are pinned (not our 90-day leaf or LE's rotating
/// intermediates) so certificate renewals don't break installed apps.
/// Same pins as the Android SDK. Applied only when the app calls
/// AppTroveSDKConfig.setSSLPinningEnabled(true).
enum SSLPinning {

    /// SHA-256 of each root's SubjectPublicKeyInfo, base64.
    static let pins: Set<String> = [
        "C5+lpZ7tcVwmwQIMcRtPbsQtWLABXhQzejna0wHFr8M=", // ISRG Root X1
        "diGVwiVYbubAI3RW4hB9xU8e/CH2GnkuvVFZE8zmgzI=", // ISRG Root X2
        "fk6IOKit1ild5647BH06ujSIq5XbCgqlbYl6ANhhi88=", // ISRG Root YR
        "sCkq5UWXjg+7mKu9lMhhYF5bGLsy7VI/UNW3tccdR7w=", // ISRG Root YE
    ]

    /// Session used for every SDK request: the pinned session when the app enabled pinning,
    /// otherwise the default Alamofire session (same as before).
    static var session: Session {
        return (AppTroveSDK.config?.isSSLPinningEnabled() ?? false) ? pinnedSession : AF
    }

    /// Created once, on the first pinned request.
    private static let pinnedSession: Session = {
        Logger.info(message: "SSL pinning enabled")
        return Session(serverTrustManager: AppTroveServerTrustManager())
    }()

    /// Base64 SHA-256 of the certificate's SubjectPublicKeyInfo, or nil for an unknown key type.
    static func spkiHash(of certificate: SecCertificate) -> String? {
        guard let key = certificate.af.publicKey,
              let attrs = SecKeyCopyAttributes(key) as? [String: Any],
              let keyType = attrs[kSecAttrKeyType as String] as? String,
              let keySize = attrs[kSecAttrKeySizeInBits as String] as? Int,
              let header = spkiHeader(keyType: keyType, keySize: keySize),
              let rawKey = SecKeyCopyExternalRepresentation(key, nil) as Data? else {
            return nil
        }
        var spki = Data(header)
        spki.append(rawKey)
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        spki.withUnsafeBytes { _ = CC_SHA256($0.baseAddress, CC_LONG(spki.count), &digest) }
        return Data(digest).base64EncodedString()
    }

    /// ASN.1 SubjectPublicKeyInfo prefix. iOS exports only the raw key, so the
    /// algorithm header is added back to get the same hash as OkHttp/openssl.
    private static func spkiHeader(keyType: String, keySize: Int) -> [UInt8]? {
        if keyType == (kSecAttrKeyTypeRSA as String) {
            switch keySize {
            case 2048: return [0x30, 0x82, 0x01, 0x22, 0x30, 0x0d, 0x06, 0x09, 0x2a, 0x86, 0x48, 0x86,
                               0xf7, 0x0d, 0x01, 0x01, 0x01, 0x05, 0x00, 0x03, 0x82, 0x01, 0x0f, 0x00]
            case 4096: return [0x30, 0x82, 0x02, 0x22, 0x30, 0x0d, 0x06, 0x09, 0x2a, 0x86, 0x48, 0x86,
                               0xf7, 0x0d, 0x01, 0x01, 0x01, 0x05, 0x00, 0x03, 0x82, 0x02, 0x0f, 0x00]
            default: return nil
            }
        }
        if keyType == (kSecAttrKeyTypeECSECPrimeRandom as String) {
            switch keySize {
            case 256: return [0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02,
                              0x01, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07, 0x03,
                              0x42, 0x00]
            case 384: return [0x30, 0x76, 0x30, 0x10, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02,
                              0x01, 0x06, 0x05, 0x2b, 0x81, 0x04, 0x00, 0x22, 0x03, 0x62, 0x00]
            default: return nil
            }
        }
        return nil
    }
}

/// Applies the pin check to *.apptrove.io; any other host gets normal system validation.
final class AppTroveServerTrustManager: ServerTrustManager, @unchecked Sendable {
    init() {
        super.init(allHostsMustBeEvaluated: false, evaluators: [:])
    }

    override func serverTrustEvaluator(forHost host: String) throws -> ServerTrustEvaluating? {
        return host.lowercased().hasSuffix(".apptrove.io") ? AppTroveRootPinsEvaluator() : nil
    }
}

/// Normal certificate + hostname validation first, then requires one pinned root key in the chain.
final class AppTroveRootPinsEvaluator: ServerTrustEvaluating {
    func evaluate(_ trust: SecTrust, forHost host: String) throws {
        try trust.af.performDefaultValidation(forHost: host)

        let chainHashes = trust.af.certificates.compactMap { SSLPinning.spkiHash(of: $0) }
        if chainHashes.contains(where: { SSLPinning.pins.contains($0) }) {
            return
        }
        Logger.error(message: "Certificate pinning failure! host: \(host), chain: \(chainHashes)")
        let error = NSError(domain: "AppTroveSSLPinning", code: -1,
                            userInfo: [NSLocalizedDescriptionKey: "Certificate pinning failure for \(host)"])
        throw AFError.serverTrustEvaluationFailed(reason: .customEvaluationFailed(error: error))
    }
}
