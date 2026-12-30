public import Job
public import SQL
import SQL_Macros
public import Time

extension SQL.Where where From == Job.Question.Row {
    public func open(at m: Time.Instant) -> Self {
        self.where { question in
            question.asked.lte(#bind(m))
                && !Job.Question.Answer.Row.where { $0.question.eq(question.number) && $0.at.lte(#bind(m)) }.exists()
                && !Job.Question.Ending.where { $0.question.eq(question.number) && $0.at.lte(#bind(m)) }.exists()
        }
    }
}
