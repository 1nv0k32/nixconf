{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ssco";
  version = "3.0.1";

  src = fetchFromGitHub {
    owner = "donn";
    repo = "ssco";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IxLs3ZkoJx10XPy8mQfcgK4QwvUJjQSaheuXKv+ikEY=";
  };

  nativeBuildInputs = [ cmake ];

  meta = {
    description = "Tiny command-line processing library for C++17";
    homepage = "https://github.com/donn/ssco";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
})
