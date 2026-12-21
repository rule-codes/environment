#if Dependency
    public import Dependency
    internal import Environment
    internal import Environment_Test

    extension __Dependency.Scope.Mode {

        public init(
            _ read: (Swift.String) -> Swift.String?,
            arguments: [Swift.String] = CommandLine.arguments
        ) {
            self =
                if Environment.previewing(read) {
                    .preview
                } else if Environment.testing(read, arguments: arguments) {
                    .test
                } else {
                    .live
                }
        }
    }
#endif
