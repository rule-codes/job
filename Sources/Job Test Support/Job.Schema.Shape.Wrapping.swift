import Job_Schema

extension Job.Schema.Shape {
    protocol Wrapping {}
}

extension Optional: Job.Schema.Shape.Wrapping {}
