# Agent guidance

Keep production code in `src/`, public C headers in `include/`, tests in `tests/`, and optional bindings in `ffi/`. Use CMake 4.5+, Ninja, Clang and LLD by default; support the configured compiler overrides. Run `make build`, `make test`, and `make format-check` for relevant changes. Use `make docs` for documentation changes and `make release` to validate a release locally. Report only checks actually run.

Dependency sources and build products belong in `.deps-cache/<configuration>/<platform>/{src,build}`; do not commit caches or build products. Reuse the pinned cmake-utils cache launcher and visibility/export checks instead of duplicating them. Keep compiler and linker flags target-scoped. Do not add unnecessary dependencies.

Raplace generates version metadata; change its templates or configuration, never generated files, and do not bypass generation. Preserve content-aware outputs and incremental Ninja behavior. A no-op build must not compile or link again. Keep the version implementation separate so Git-state changes have limited impact.

Public ABI changes require explicit exported C symbols, stable ownership and error rules, and matching shared/static definitions. Exercise installed consumers. Preserve Windows DLL import/export behavior and independent static and shared targets. Rust and Go are optional: removing either must not require its toolchain for a native build.

The documentation build combines Doxygen, rustdoc and Golds with a shared site and validates links. Keep optional language pages conditional. The release workflow invokes the pinned shared builder without its publisher and uses the guarded publisher to prevent replacing released assets. Keep tags, package versions and checksums consistent. Do not publish releases without authorization.

The local hook formats staged content while preserving unstaged edits. CI checks pull requests without write credentials; trusted default-branch pushes can format and push, then validate the resulting revision. Never introduce placeholder workflows or claim unexecuted tests passed.
