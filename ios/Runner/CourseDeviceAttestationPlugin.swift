import CryptoKit
import DeviceCheck
import Flutter
import Security
import UIKit

final class CourseDeviceAttestationPlugin {
  private static let channelName = "italir_pothe/course_device_integrity"
  private static let keyIdDefaultsKeyPrefix = "course_device_app_attest_key_id_v1_"
  private static let developmentKeyTagPrefix = "com.italirpote.course-device.development-v1."

  private let channel: FlutterMethodChannel
  private let service = DCAppAttestService.shared

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  func dispose() {
    channel.setMethodCallHandler(nil)
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getIdentity":
      guard let namespace = namespace(call) else {
        result(flutterErrorMessage("INVALID_ARGUMENTS", "A signed-in user key namespace is required.")); return
      }
      if appAttestEnabled(call) {
        guard service.isSupported else {
          result(flutterErrorMessage("APP_ATTEST_UNSUPPORTED", "App Attest is unavailable on this device.")); return
        }
        ensureKey(namespace: namespace) { response in response.fold(onSuccess: { result(self.identity($0)) }, onFailure: { result(self.flutterError($0)) }) }
      } else {
        do { result(try developmentIdentity(namespace: namespace)) }
        catch { result(flutterError(error)) }
      }
    case "createProof":
      if appAttestEnabled(call) {
        guard service.isSupported else {
          result(flutterErrorMessage("APP_ATTEST_UNSUPPORTED", "App Attest is unavailable on this device.")); return
        }
        createProof(call, result: result)
      } else {
        createDevelopmentProof(call, result: result)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func createDevelopmentProof(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard
      let arguments = call.arguments as? [String: Any],
      let encoded = arguments["clientDataBase64"] as? String,
      let clientData = Data(base64Encoded: encoded),
      let namespace = arguments["keyNamespace"] as? String,
      !namespace.isEmpty
    else {
      result(flutterErrorMessage("INVALID_ARGUMENTS", "Valid backend client data is required.")); return
    }

    do {
      let privateKey = try developmentPrivateKey(namespace: namespace)
      var error: Unmanaged<CFError>?
      guard let signature = SecKeyCreateSignature(
        privateKey,
        .ecdsaSignatureMessageX962SHA256,
        clientData as CFData,
        &error
      ) as Data? else {
        throw error?.takeRetainedValue() ?? NSError(
          domain: "CourseDeviceAttestation",
          code: 4,
          userInfo: [NSLocalizedDescriptionKey: "The development device proof could not be signed."]
        )
      }
      var response = try developmentIdentity(namespace: namespace)
      response["signatureBase64"] = signature.base64EncodedString()
      result(response)
    } catch {
      result(flutterError(error))
    }
  }

  private func createProof(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard
      let arguments = call.arguments as? [String: Any],
      let encoded = arguments["clientDataBase64"] as? String,
      let clientData = Data(base64Encoded: encoded),
      let requiresAttestation = arguments["requiresAttestation"] as? Bool,
      let namespace = arguments["keyNamespace"] as? String,
      !namespace.isEmpty
    else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Valid backend client data is required.", details: nil))
      return
    }
    let clientDataHash = Data(SHA256.hash(data: clientData))
    ensureKey(namespace: namespace) { response in
      response.fold(onSuccess: { keyId in
        if requiresAttestation {
          self.service.attestKey(keyId, clientDataHash: clientDataHash) { object, error in
            if let error {
              result(self.appAttestOperationError(error, namespace: namespace)); return
            }
            guard let object else { result(self.flutterErrorMessage("APP_ATTEST_EMPTY", "App Attest returned no attestation.")); return }
            result(self.identity(keyId).merging(["attestationToken": object.base64EncodedString()]) { _, new in new })
          }
        } else {
          self.service.generateAssertion(keyId, clientDataHash: clientDataHash) { assertion, error in
            if let error {
              result(self.appAttestOperationError(error, namespace: namespace)); return
            }
            guard let assertion else { result(self.flutterErrorMessage("APP_ATTEST_EMPTY", "App Attest returned no assertion.")); return }
            result(self.identity(keyId).merging(["assertionBase64": assertion.base64EncodedString()]) { _, new in new })
          }
        }
      }, onFailure: { result(self.flutterError($0)) })
    }
  }

  private func ensureKey(namespace: String, completion: @escaping (Result<String, Error>) -> Void) {
    let defaultsKey = keyIdDefaultsKey(namespace)
    if let keyId = UserDefaults.standard.string(forKey: defaultsKey), !keyId.isEmpty {
      completion(.success(keyId))
      return
    }
    service.generateKey { keyId, error in
      if let error { completion(.failure(error)); return }
      guard let keyId else {
        completion(.failure(NSError(domain: "CourseDeviceAttestation", code: 1, userInfo: [NSLocalizedDescriptionKey: "App Attest returned no key identifier."])))
        return
      }
      UserDefaults.standard.set(keyId, forKey: defaultsKey)
      completion(.success(keyId))
    }
  }

  private func namespace(_ call: FlutterMethodCall) -> String? {
    guard let arguments = call.arguments as? [String: Any] else { return nil }
    return (arguments["keyNamespace"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private func identity(_ keyId: String) -> [String: String] {
    let label = UIDevice.current.name.trimmingCharacters(in: .whitespacesAndNewlines)
    return [
      "platform": "ios",
      "deviceKeyId": keyId,
      "deviceLabel": label.isEmpty ? "iOS device" : label,
    ]
  }

  private func developmentIdentity(namespace: String) throws -> [String: String] {
    let privateKey = try developmentPrivateKey(namespace: namespace)
    guard
      let publicKey = SecKeyCopyPublicKey(privateKey),
      let external = SecKeyCopyExternalRepresentation(publicKey, nil) as Data?
    else {
      throw NSError(
        domain: "CourseDeviceAttestation",
        code: 2,
        userInfo: [NSLocalizedDescriptionKey: "The development device public key is unavailable."]
      )
    }
    let publicKeyDer = try p256SubjectPublicKeyInfo(external)
    let label = UIDevice.current.name.trimmingCharacters(in: .whitespacesAndNewlines)
    return [
      "platform": "ios",
      "deviceKeyId": base64Url(Data(SHA256.hash(data: publicKeyDer))),
      "deviceLabel": label.isEmpty ? "iOS development device" : label,
      "publicKeyPem": pem(publicKeyDer),
    ]
  }

  private func developmentPrivateKey(namespace: String) throws -> SecKey {
    let tag = developmentKeyTag(namespace)
    let query: [CFString: Any] = [
      kSecClass: kSecClassKey,
      kSecAttrApplicationTag: tag,
      kSecAttrKeyType: kSecAttrKeyTypeECSECPrimeRandom,
      kSecReturnRef: true,
    ]
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    if status == errSecSuccess, let key = item { return (key as! SecKey) }
    guard status == errSecItemNotFound else {
      throw keychainError(status)
    }

    let attributes: [CFString: Any] = [
      kSecAttrKeyType: kSecAttrKeyTypeECSECPrimeRandom,
      kSecAttrKeySizeInBits: 256,
      kSecPrivateKeyAttrs: [
        kSecAttrIsPermanent: true,
        kSecAttrApplicationTag: tag,
        kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
      ],
    ]
    var error: Unmanaged<CFError>?
    if let key = SecKeyCreateRandomKey(attributes as CFDictionary, &error) {
      return key
    }
    if let keychainError = error?.takeRetainedValue() { throw keychainError }
    throw NSError(
      domain: "CourseDeviceAttestation",
      code: 3,
      userInfo: [NSLocalizedDescriptionKey: "The development device key could not be created."]
    )
  }

  private func developmentKeyTag(_ namespace: String) -> Data {
    let digest = Data(SHA256.hash(data: Data(namespace.utf8)))
    return Data((Self.developmentKeyTagPrefix + base64Url(digest)).utf8)
  }

  private func p256SubjectPublicKeyInfo(_ point: Data) throws -> Data {
    guard point.count == 65 && point.first == 0x04 else {
      throw NSError(
        domain: "CourseDeviceAttestation",
        code: 5,
        userInfo: [NSLocalizedDescriptionKey: "The development device public key format is invalid."]
      )
    }
    let prefix: [UInt8] = [
      0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2A, 0x86, 0x48, 0xCE,
      0x3D, 0x02, 0x01, 0x06, 0x08, 0x2A, 0x86, 0x48, 0xCE, 0x3D,
      0x03, 0x01, 0x07, 0x03, 0x42, 0x00,
    ]
    return Data(prefix) + point
  }

  private func pem(_ data: Data) -> String {
    let encoded = data.base64EncodedString()
    let lines = stride(from: 0, to: encoded.count, by: 64).map { offset -> String in
      let start = encoded.index(encoded.startIndex, offsetBy: offset)
      let end = encoded.index(start, offsetBy: min(64, encoded.distance(from: start, to: encoded.endIndex)))
      return String(encoded[start..<end])
    }
    return "-----BEGIN PUBLIC KEY-----\n" + lines.joined(separator: "\n") + "\n-----END PUBLIC KEY-----\n"
  }

  private func base64Url(_ data: Data) -> String {
    data.base64EncodedString()
      .replacingOccurrences(of: "/", with: "_")
      .replacingOccurrences(of: "+", with: "-")
      .replacingOccurrences(of: "=", with: "")
  }

  private func keychainError(_ status: OSStatus) -> NSError {
    NSError(
      domain: NSOSStatusErrorDomain,
      code: Int(status),
      userInfo: [NSLocalizedDescriptionKey: SecCopyErrorMessageString(status, nil) as String? ?? "Keychain operation failed."]
    )
  }

  private func appAttestEnabled(_ call: FlutterMethodCall) -> Bool {
    guard let arguments = call.arguments as? [String: Any] else { return true }
    return arguments["appAttestEnabled"] as? Bool ?? true
  }

  private func flutterError(_ error: Error) -> FlutterError {
    FlutterError(code: "APP_ATTEST_FAILED", message: error.localizedDescription, details: nil)
  }

  private func appAttestOperationError(_ error: Error, namespace: String) -> FlutterError {
    let nsError = error as NSError
    if nsError.domain == DCErrorDomain && nsError.code == DCError.invalidKey.rawValue {
      // App Attest keys do not survive every restore/reinstall scenario. Forget
      // only the rejected local identifier so the next explicit retry creates
      // and attests a fresh key; verification is never bypassed.
      UserDefaults.standard.removeObject(forKey: keyIdDefaultsKey(namespace))
      return flutterErrorMessage(
        "APP_ATTEST_INVALID_KEY",
        "This device's App Attest key is no longer valid. Please retry device verification."
      )
    }
    return flutterError(error)
  }

  private func keyIdDefaultsKey(_ namespace: String) -> String {
    Self.keyIdDefaultsKeyPrefix + Data(SHA256.hash(data: Data(namespace.utf8))).base64EncodedString()
      .replacingOccurrences(of: "/", with: "_")
      .replacingOccurrences(of: "+", with: "-")
      .replacingOccurrences(of: "=", with: "")
  }

  private func flutterErrorMessage(_ code: String, _ message: String) -> FlutterError {
    FlutterError(code: code, message: message, details: nil)
  }
}

private extension Result {
  func fold(onSuccess: (Success) -> Void, onFailure: (Failure) -> Void) {
    switch self { case .success(let value): onSuccess(value); case .failure(let error): onFailure(error) }
  }
}
