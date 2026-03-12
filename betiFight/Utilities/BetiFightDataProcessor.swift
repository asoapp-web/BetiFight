import Foundation

final class BetiFightDataProcessor {

    static func bfProcessResourceData(_ input: String) -> String? {
        guard let bfData = Data(base64Encoded: input) else {
            return nil
        }
        return String(data: bfData, encoding: .utf8)
    }

    static func bfGetProcessedResource() -> String? {
        let bfRawData = BetiFightResourceProvider.bfGetResourceConfiguration()
        return bfProcessResourceData(bfRawData)
    }
}
