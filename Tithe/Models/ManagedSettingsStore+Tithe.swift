import ManagedSettings

extension ManagedSettingsStore.Name {
    /// Named store used to scope shield application/removal to Tithe focus sessions.
    /// Using a named store prevents interference with other ManagedSettings clients on the device.
    static let titheSession = Self("tithe.focus.session")
}
