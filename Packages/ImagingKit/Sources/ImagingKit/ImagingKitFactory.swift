/// Non-UI "Kit" package public entry point (CLAUDE.md Factory pattern):
/// the concrete `ImagePreparer` stays internal, callers get the protocol.
public enum ImagingKitFactory {
    public static func live() -> some ImagePreparing {
        ImagePreparer()
    }
}
