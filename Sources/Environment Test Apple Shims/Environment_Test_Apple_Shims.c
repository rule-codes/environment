// Windows exports no symbol of an executable unless the linker is told to, and SwiftPM compiles each module
// there with -static: without this, the lookup of the adapter's install function finds nothing.
#ifdef _WIN32
#pragma comment(linker, "/EXPORT:swift_issue_reporting_install")
#endif

// Linux keeps an executable's symbols out of the table a lookup by name reads, and SwiftPM's native build system
// does not ask the linker to export them: without this, the adapter is linked and never found.
#if defined(__linux__) && !defined(__ANDROID__)
extern void swift_issue_reporting_install(void);

__attribute__((constructor)) static void environment_install_issue_recorder(void) {
    swift_issue_reporting_install();
}
#endif
