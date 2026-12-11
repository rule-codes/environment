#if Dependency
    public import Dependency
    internal import Environment

    extension __DependencyContext {

        public static func detect() -> Mode {
            Mode { Environment.task.read($0) }
        }
    }
#endif
