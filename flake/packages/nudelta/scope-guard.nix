{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "scope-guard";
  version = "0.9.1";

  src = fetchFromGitHub {
    owner = "Neargye";
    repo = "scope_guard";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Bs8dr5t9LQ6FyM6btpDBAEvyiKoCF2H99RRFAQfx7/I=";
  };

  nativeBuildInputs = [ cmake ];

  # Header-only; the bundled test suite fails -Werror on newer GCC.
  cmakeFlags = [
    (lib.cmakeBool "SCOPE_GUARD_OPT_BUILD_EXAMPLES" false)
    (lib.cmakeBool "SCOPE_GUARD_OPT_BUILD_TESTS" false)
  ];

  meta = {
    description = "Scope Guard & Defer C++ library";
    homepage = "https://github.com/Neargye/scope_guard";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
})
