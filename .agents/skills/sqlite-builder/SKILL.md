---
name: sqlite-builder
description: Generates SQLite database schemas and data access objects (DAOs) for tracking gym workouts and logs.
---

# SQLite Schema Instructions

When creating or modifying database models for workout tracking:

1. **Models & DAOs**:
   - Place database helper files strictly inside `lib/core/database/`.
   - Every model class must implement `toMap()` and `fromMap(Map<String, dynamic> map)` methods.

2. **Data Integrity**:
   - Primary keys must be autoincrementing integers.
   - Store timestamps as ISO-8601 strings (`DateTime.now().toIso8601String()`).
   - Ensure foreign keys (e.g., linking a `set_entry` to a `workout_session`) include `ON DELETE CASCADE`.