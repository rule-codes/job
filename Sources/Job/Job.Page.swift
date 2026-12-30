public import JSON
public import JSON_Macros

extension Job {
    @Coded
    public struct Page<Row: JSON.Coded & Hashable & Sendable>: JSON.Coded, Hashable, Sendable {
        public let rows: [Row]
        public let more: Bool

        public init(rows: [Row], more: Bool) {
            self.rows = rows
            self.more = more
        }
    }
}
