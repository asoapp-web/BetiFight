import Foundation

final class APICache {
    private var cache: [String: CacheEntry] = [:]
    private let queue = DispatchQueue(label: "com.betifight.cache", attributes: .concurrent)

    struct CacheEntry {
        let data: Any
        let expiresAt: Date
    }

    func get<T>(key: String) -> T? {
        queue.sync {
            guard let entry = cache[key],
                  entry.expiresAt > Date() else {
                cache.removeValue(forKey: key)
                return nil
            }
            return entry.data as? T
        }
    }

    func set<T>(key: String, value: T, ttl: TimeInterval) {
        queue.async(flags: .barrier) {
            let expiresAt = Date().addingTimeInterval(ttl)
            self.cache[key] = CacheEntry(data: value, expiresAt: expiresAt)
        }
    }

    func clear() {
        queue.async(flags: .barrier) {
            self.cache.removeAll()
        }
    }
}
