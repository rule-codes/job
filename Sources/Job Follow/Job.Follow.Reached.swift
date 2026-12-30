import Job
import SQL
import SQL_Macros

extension Job.Follow {
    @Table("reached")
    struct Reached {
        let job: Job.Number
    }
}
