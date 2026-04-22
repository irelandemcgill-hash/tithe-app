## Deferred Items

### Discovered during 08-02 execution

**AuthService.swift: main actor isolation error**
- File: `Tithe/Services/AuthService.swift` line 88
- Error: `main actor-isolated property 'currentNonce' can not be referenced from a nonisolated context`
- Status: Pre-existing, out of scope for 08-02. Build succeeded in incremental mode.
- Likely addressed in 08-03 when AuthService is fully wired.
