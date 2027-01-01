public import ISO_9075_11_Test_Support
public import Job_Schema

extension Job.Schema {
    public struct Shape: Equatable, CustomStringConvertible {
        public let name: String
        public let columns: [Column]
    }
}

extension Job.Schema.Shape {
    public var description: String {
        (["TABLE \(name)"] + columns.map { "  \($0.name)\($0.nullable ? "" : " NOT NULL")" }).joined(separator: "\n")
    }

    public static func sorted(_ shapes: [Self]) -> [Self] {
        shapes.map { Self(name: $0.name, columns: $0.columns.sorted { $0.name < $1.name }) }.sorted { $0.name < $1.name }
    }

    public static func sorted(_ tables: [ISO.`9075`.`11`.Schema.Table]) -> [Self] {
        sorted(tables.map(Self.init))
    }

    private init(_ table: ISO.`9075`.`11`.Schema.Table) {
        self.init(name: table.name, columns: table.columns.map { Column(name: $0.name, nullable: $0.nullable) })
    }
}
