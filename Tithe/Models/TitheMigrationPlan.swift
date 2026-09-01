import SwiftData

enum TitheMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SchemaV1.self, SchemaV2.self, SchemaV3.self, SchemaV4.self, SchemaV5.self] }
    static var stages: [MigrationStage] {
        [
            // V1→V2: adds FocusSession — no data transform needed
            MigrationStage.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self),
            // V2→V3: adds WorthyHabit, HabitCompletion, HabitQuizResponse — no existing model changes
            MigrationStage.lightweight(fromVersion: SchemaV2.self, toVersion: SchemaV3.self),
            // V3→V4: adds community hook fields to UserProfile and source +
            // fitness-delta fields to FocusSession. Every new attribute is
            // optional or defaulted, so the stage stays lightweight.
            MigrationStage.lightweight(fromVersion: SchemaV3.self, toVersion: SchemaV4.self),
            // V4→V5: adds habitsBound (default false) to UserProfile — every
            // new attribute defaulted, lightweight stage. NOT YET LIVE: the
            // real app container (ModelContainerLoader.swift) still opens at
            // SchemaV4, so this stage is declared and tested (SchemaV5Tests,
            // ad hoc in-memory containers) but not yet exercised by a real
            // store migration — see SchemaV5.swift's header for why.
            MigrationStage.lightweight(fromVersion: SchemaV4.self, toVersion: SchemaV5.self)
        ]
    }
}
