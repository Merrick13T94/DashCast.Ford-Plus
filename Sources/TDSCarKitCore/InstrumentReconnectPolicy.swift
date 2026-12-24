import Foundation

/// 仪表连接意外中断后的有限恢复策略。
/// 只描述重试节奏与稳定连接阈值，不执行网络操作，便于协议测试覆盖。
struct InstrumentReconnectPolicy: Equatable {
    let maximumAttempts: Int
    let delays: [TimeInterval]
    let stableConnectionDuration: TimeInterval

    /// 默认：最多 3 次，间隔 2/5/10 秒，连续连接 30 秒后重置重试计数。
    static let standard = InstrumentReconnectPolicy(maximumAttempts: 3, delays: [2, 5, 10], stableConnectionDuration: 30)

    init(maximumAttempts: Int, delays: [TimeInterval], stableConnectionDuration: TimeInterval) {
        self.maximumAttempts = max(0, maximumAttempts)
        self.delays = delays.map { max(0, $0) }
        self.stableConnectionDuration = max(0, stableConnectionDuration)
    }

    /// 第 attempt 次重连（从 1 开始）的等待时间；超出上限时返回 nil。
    func delay(forAttempt attempt: Int) -> TimeInterval? {
        guard attempt >= 1, attempt <= maximumAttempts else { return nil }
        guard !delays.isEmpty else { return 0 }
        return delays[min(attempt - 1, delays.count - 1)]
    }
}
