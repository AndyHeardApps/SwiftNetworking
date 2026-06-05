import Foundation
import CryptoKit
import Security

// MARK: - Outcome
extension CertificatePinning {

    enum Outcome {

        // MARK: - Cases
        case accept
        case reject
        case noPins
    }
}

// MARK: - Evaluation
extension CertificatePinning {

    func evaluate(
        serverTrust: SecTrust,
        host: String
    ) -> Outcome {

        guard
            let pins = pinsByHost[host],
            !pins.isEmpty
        else {
            return .noPins
        }

        guard SecTrustEvaluateWithError(serverTrust, nil) else {
            return .reject
        }

        guard let chain = SecTrustCopyCertificateChain(serverTrust) as? [SecCertificate] else {
            return .reject
        }

        for certificate in chain {
            let certificateHash = Self.sha256(SecCertificateCopyData(certificate) as Data)

            if pins.contains(.certificate(certificateHash)) {
                return .accept
            }

            if
                let spki = Self.subjectPublicKeyInfo(of: certificate),
                pins.contains(.publicKey(Self.sha256(spki)))
            {
                return .accept
            }
        }

        return .reject
    }
}

// MARK: - Hashing
extension CertificatePinning {

    static func sha256(_ data: Data) -> Data {
        Data(SHA256.hash(data: data))
    }
}

// MARK: - Subject public key info
extension CertificatePinning {

    static func subjectPublicKeyInfo(of certificate: SecCertificate) -> Data? {

        guard let key = SecCertificateCopyKey(certificate) else {
            return nil
        }

        guard
            let attributes = SecKeyCopyAttributes(key) as? [CFString: Any],
            let header = spkiHeader(for: attributes),
            let keyData = SecKeyCopyExternalRepresentation(key, nil) as Data?
        else {
            return nil
        }

        return header + keyData
    }

    private static func spkiHeader(for attributes: [CFString: Any]) -> Data? {

        guard
            let keyType = attributes[kSecAttrKeyType] as? String,
            let keySize = attributes[kSecAttrKeySizeInBits] as? Int
        else {
            return nil
        }

        let isRSA = keyType == (kSecAttrKeyTypeRSA as String)
        let isEC = keyType == (kSecAttrKeyTypeECSECPrimeRandom as String)

        switch (isRSA, isEC, keySize) {
        case (true, _, 2048):
            return Data(rsa2048Header)
        case (true, _, 4096):
            return Data(rsa4096Header)
        case (_, true, 256):
            return Data(ecP256Header)
        case (_, true, 384):
            return Data(ecP384Header)
        default:
            return nil
        }
    }

    private static let rsa2048Header: [UInt8] = [
        0x30, 0x82, 0x01, 0x22, 0x30, 0x0d, 0x06, 0x09, 0x2a, 0x86, 0x48, 0x86,
        0xf7, 0x0d, 0x01, 0x01, 0x01, 0x05, 0x00, 0x03, 0x82, 0x01, 0x0f, 0x00
    ]

    private static let rsa4096Header: [UInt8] = [
        0x30, 0x82, 0x02, 0x22, 0x30, 0x0d, 0x06, 0x09, 0x2a, 0x86, 0x48, 0x86,
        0xf7, 0x0d, 0x01, 0x01, 0x01, 0x05, 0x00, 0x03, 0x82, 0x02, 0x0f, 0x00
    ]

    private static let ecP256Header: [UInt8] = [
        0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02,
        0x01, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07, 0x03,
        0x42, 0x00
    ]

    private static let ecP384Header: [UInt8] = [
        0x30, 0x76, 0x30, 0x10, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02,
        0x01, 0x06, 0x05, 0x2b, 0x81, 0x04, 0x00, 0x22, 0x03, 0x62, 0x00
    ]
}
