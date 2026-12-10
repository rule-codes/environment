#if Dependency
    public import Dependency
    internal import Environment

    extension __DependencyContext {

        public static func detect() -> Mode {
            switch Environment.Host.current {
            case .live: .live
            case .test: .test
            case .preview: .preview
            }
        }
    }
#endif
