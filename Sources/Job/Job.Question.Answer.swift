public import JSON
public import JSON_Macros
internal import JSON_Time
import Product_Macro
public import Time

extension Job.Question {
    @Memberwise
    @Coded
    public struct Answer: JSON.Coded, Hashable, Sendable {
        public let question: Job.Question.Number
        public let by: String
        public let at: Time.Instant
        public let text: String
        public let approved: Bool
    }
}
