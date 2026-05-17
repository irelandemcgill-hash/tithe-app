import SwiftData

enum TitheMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SchemaV1.self, SchemaV2.self, SchemaV3.self] }
    static var stages: [MigrationStage] {
        [
            // V1→V2: adds FocusSession — no data transform needed
            MigrationStage.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self),
            // V2→V3: adds WorthyHabit, HabitCompletion, HabitQuizResponse — no existing model changes
            MigrationStage.lightweight(fromVersion: SchemaV2.self, toVersion: SchemaV3.self)
        ]
    }
}
