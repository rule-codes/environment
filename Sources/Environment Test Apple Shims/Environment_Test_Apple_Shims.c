// Windows exports no symbol of an executable unless the linker is told to, and SwiftPM compiles each module
// there with -static: without this, the lookup of the adapter's install function finds nothing.
#ifdef _WIN32
#pragma comment(linker, "/EXPORT:swift_issue_reporting_install")
#endif
