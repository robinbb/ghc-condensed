{-# OPTIONS_GHC -Wno-missing-signatures #-}
module Packages (
    -- * GHC packages
    array, base, binary, bytestring, cabal, cabalSyntax, changelogD, checkPpr,
    checkExact, countDeps,
    compareSizes, compiler, containers, deepseq, deriveConstants, directory, dumpDecls,
    exceptions, filepath, fileio, genapply, genprimopcode, ghc, ghcBignum, ghcBoot, ghcBootTh, ghcBootThNext, ghcPlatform,
    ghcCompact, ghcConfig, ghcExperimental, ghcHeap, ghcInternal, ghci, ghciWrapper, ghcPkg, ghcPrim,
    ghcToolchain, ghcToolchainBin, haddockApi, haddockLibrary, haddock, haskeline,
    hsc2hs, hp2ps, hpc, hpcBin, integerGmp, iservProxy,
    libffi, mtl, osString, parsec, pretty, primitive, process, remoteIserv, rts,
    runGhc, semaphoreCompat, stm, templateHaskell, thLift, thQuasiquoter, terminfo, text, time, timeout,
    transformers, unlit, unix, win32, xhtml,
    lintersCommon, lintNotes, lintCodes, lintCommitMsg, lintSubmoduleRefs, lintWhitespace,
    cabalInstallPackages, isCabalInstallPackage,
    http, async, atomicCounter, base16Bytestring, base64Bytestring, cryptohashSha256, directoryOspathStreaming, echo, ed25519, editDistance, hackageSecurity, hashable, network, networkUri, openBrowser, random, regexBase, regexPosix, resolv, safeExceptions, splitmix, tar, thCompat, unorderedContainers, zlib, cabalInstallSolver, hooksExe, cabalInstall, cabalInstallBin,
    ghcPackages, isGhcPackage,

    -- * Package information
    crossPrefix, programBasename, programName, nonHsMainPackage, programPath, timeoutPath,
    ) where

import Hadrian.Package
import Hadrian.Utilities

import Base
import Context.Type
import Oracles.Setting

-- | These are all GHC packages we know about. Build rules will be generated for
-- all of them. However, not all of these packages will be built. For example,
-- package 'win32' is built only on Windows. @GHC.defaultPackages@ defines
-- default conditions for building each package. Users can add their own
-- packages and modify build default build conditions in "UserSettings".
ghcPackages :: [Package]
ghcPackages =
    [ array, base, binary, bytestring, cabalSyntax, cabal, changelogD, checkPpr, checkExact, countDeps
    , compareSizes, compiler, containers, deepseq, deriveConstants, directory, dumpDecls
    , exceptions, filepath, genapply, genprimopcode, ghc, ghcBignum, ghcBoot, ghcBootTh, ghcBootThNext, ghcPlatform
    , ghcCompact, ghcConfig, ghcExperimental, ghcHeap, ghcInternal, ghci, ghciWrapper, ghcPkg, ghcPrim
    , ghcToolchain, ghcToolchainBin, haddockApi, haddockLibrary, haddock, haskeline, hsc2hs
    , hp2ps, hpc, hpcBin, integerGmp, libffi, mtl, osString
    , parsec, pretty, process, rts, runGhc, stm, semaphoreCompat, templateHaskell, thLift, thQuasiquoter
    , terminfo, text, time, transformers, unlit, unix, win32, xhtml, fileio
    , timeout
    , lintersCommon
    , lintNotes, lintCodes, lintCommitMsg, lintSubmoduleRefs, lintWhitespace ]
    ++ cabalInstallPackages

-- TODO: Optimise by switching to sets of packages.
isGhcPackage :: Package -> Bool
isGhcPackage = (`elem` ghcPackages)

-- | Package definitions, see 'Package'.
array, base, binary, bytestring, cabalSyntax, cabal, changelogD, checkPpr, checkExact, countDeps,
  compareSizes, compiler, containers, deepseq, deriveConstants, directory, dumpDecls,
  exceptions, filepath, genapply, genprimopcode, ghc, ghcBignum, ghcBoot, ghcBootTh, ghcBootThNext, ghcPlatform,
  ghcCompact, ghcConfig, ghcExperimental, ghcHeap, ghci, ghcInternal, ghciWrapper, ghcPkg, ghcPrim,
  ghcToolchain, ghcToolchainBin, haddockLibrary, haddockApi, haddock, haskeline, hsc2hs,
  hp2ps, hpc, hpcBin, integerGmp, iservProxy, remoteIserv, libffi, mtl,
  osString, parsec, pretty, primitive, process, rts, runGhc, semaphoreCompat, stm, templateHaskell, thLift, thQuasiquoter,
  terminfo, text, time, transformers, unlit, unix, win32, xhtml,
  timeout,
  lintersCommon, lintNotes, lintCodes, lintCommitMsg, lintSubmoduleRefs, lintWhitespace
    :: Package
array               = lib  "array"
base                = lib  "base"
binary              = lib  "binary"
bytestring          = lib  "bytestring"
cabalSyntax         = lib  "Cabal-syntax"    `setPath` "libraries/Cabal/Cabal-syntax"
cabal               = lib  "Cabal"           `setPath` "libraries/Cabal/Cabal"
changelogD          = util "changelog-d"
checkPpr            = util "check-ppr"
checkExact          = util "check-exact"
countDeps           = util "count-deps"
compareSizes        = util "compareSizes"    `setPath` "utils/compare_sizes"
compiler            = top  "ghc"             `setPath` "compiler"
containers          = lib  "containers"      `setPath` "libraries/containers/containers"
deepseq             = lib  "deepseq"
deriveConstants     = util "deriveConstants"
directory           = lib  "directory"
dumpDecls           = util "dump-decls"
exceptions          = lib  "exceptions"
filepath            = lib  "filepath"
fileio              = lib  "file-io"
genapply            = util "genapply"
genprimopcode       = util "genprimopcode"
ghc                 = prg  "ghc-bin"         `setPath` "ghc"
ghcBignum           = lib  "ghc-bignum"
ghcBoot             = lib  "ghc-boot"
ghcBootTh           = lib  "ghc-boot-th"
ghcBootThNext       = lib  "ghc-boot-th-next"
ghcPlatform         = lib  "ghc-platform"
ghcCompact          = lib  "ghc-compact"
ghcConfig           = prg  "ghc-config"      `setPath` "testsuite/ghc-config"
ghcExperimental     = lib  "ghc-experimental"
ghcHeap             = lib  "ghc-heap"
ghcInternal         = lib  "ghc-internal"
ghci                = lib  "ghci"
ghciWrapper         = prg  "ghci-wrapper"    `setPath` "driver/ghci"
                      -- See Note [Hadrian's ghci-wrapper package]
ghcPkg              = util "ghc-pkg"
ghcPrim             = lib  "ghc-prim"
ghcToolchain        = lib  "ghc-toolchain"     `setPath` "utils/ghc-toolchain"
ghcToolchainBin     = prg  "ghc-toolchain-bin" `setPath` "utils/ghc-toolchain/exe" -- workaround for #23690
haddockLibrary      = lib "haddock-library" `setPath` "utils/haddock/haddock-library"
haddockApi          = lib "haddock-api" `setPath` "utils/haddock/haddock-api"
haddock             = util "haddock"
haskeline           = lib  "haskeline"
hsc2hs              = util "hsc2hs"
hp2ps               = util "hp2ps"
hpc                 = lib  "hpc"
hpcBin              = util "hpc-bin"         `setPath` "utils/hpc"
integerGmp          = lib  "integer-gmp"
iservProxy          = util "iserv-proxy"
libffi              = lib  "libffi-clib"
mtl                 = lib  "mtl"
osString            = lib  "os-string"
parsec              = lib  "parsec"
pretty              = lib  "pretty"
primitive           = lib  "primitive"
process             = lib  "process"
remoteIserv         = util "remote-iserv"
rts                 = top  "rts"
runGhc              = util "runghc"
semaphoreCompat     = lib  "semaphore-compat"
stm                 = lib  "stm"
templateHaskell     = lib  "template-haskell"
thLift              = lib  "template-haskell-lift"
thQuasiquoter       = lib  "template-haskell-quasiquoter"
terminfo            = lib  "terminfo"
text                = lib  "text"
time                = lib  "time"
timeout             = util "timeout"         `setPath` "testsuite/timeout"
transformers        = lib  "transformers"
unlit               = util "unlit"
unix                = lib  "unix"
win32               = lib  "Win32"
xhtml               = lib  "xhtml"

-- | cabal-install, which Hadrian builds into the stage's bin directory, and
-- the libraries it needs beyond the boot packages (the cabal project's
-- dependencies, absorbed into libraries/).
cabalInstallPackages :: [Package]
cabalInstallPackages = [ http, async, atomicCounter, base16Bytestring, base64Bytestring, cryptohashSha256, directoryOspathStreaming, echo, ed25519, editDistance, hackageSecurity, hashable, network, networkUri, openBrowser, random, regexBase, regexPosix, resolv, safeExceptions, splitmix, tar, thCompat, unorderedContainers, zlib, cabalInstallSolver, hooksExe, cabalInstall, cabalInstallBin ]

-- | Is the package one of cabal-install's, which are built against and
-- registered in their own package database? See Note [The cabal-install
-- package database] in "Context".
isCabalInstallPackage :: Package -> Bool
isCabalInstallPackage = (`elem` cabalInstallPackages)

http, async, atomicCounter, base16Bytestring, base64Bytestring, cryptohashSha256, directoryOspathStreaming, echo, ed25519, editDistance, hackageSecurity, hashable, network, networkUri, openBrowser, random, regexBase, regexPosix, resolv, safeExceptions, splitmix, tar, thCompat, unorderedContainers, zlib, cabalInstallSolver, hooksExe, cabalInstall, cabalInstallBin :: Package
http                     = lib  "HTTP"
async                    = lib  "async"
atomicCounter            = lib  "atomic-counter"
base16Bytestring         = lib  "base16-bytestring"
base64Bytestring         = lib  "base64-bytestring"
cryptohashSha256         = lib  "cryptohash-sha256"
directoryOspathStreaming = lib  "directory-ospath-streaming"
echo                     = lib  "echo"
ed25519                  = lib  "ed25519"
editDistance             = lib  "edit-distance"
hackageSecurity          = lib  "hackage-security"
hashable                 = lib  "hashable"
network                  = lib  "network"
networkUri               = lib  "network-uri"
openBrowser              = lib  "open-browser"
random                   = lib  "random"
regexBase                = lib  "regex-base"
regexPosix               = lib  "regex-posix"
resolv                   = lib  "resolv"
safeExceptions           = lib  "safe-exceptions"
splitmix                 = lib  "splitmix"
tar                      = lib  "tar"
thCompat                 = lib  "th-compat"
unorderedContainers      = lib  "unordered-containers"
zlib                     = lib  "zlib"
cabalInstallSolver       = lib  "cabal-install-solver" `setPath` "libraries/Cabal/cabal-install-solver"
hooksExe                 = lib  "hooks-exe"       `setPath` "libraries/Cabal/hooks-exe"
cabalInstall             = lib  "cabal-install"   `setPath` "libraries/Cabal/cabal-install"
cabalInstallBin          = util "cabal-install-bin"

lintersCommon       = lib     "linters-common"      `setPath` "linters/linters-common"
lintNotes           = linter  "lint-notes"
lintCodes           = linter  "lint-codes"
lintCommitMsg       = linter  "lint-commit-msg"
lintSubmoduleRefs   = linter  "lint-submodule-refs"
lintWhitespace      = linter  "lint-whitespace"

-- | Construct a library package, e.g. @array@.
lib :: PackageName -> Package
lib name = library name ("libraries" -/- name)

-- | Construct a top-level library package, e.g. @compiler@.
top :: PackageName -> Package
top name = library name name

-- | Construct a top-level program package, e.g. @ghc@.
prg :: PackageName -> Package
prg name = program name name

-- | Construct a utility package, e.g. @haddock@.
util :: PackageName -> Package
util name = program name ("utils" -/- name)

-- | Construct a linter executable program (lives in the \"linters\" subdirectory).
linter :: PackageName -> Package
linter name = program name ("linters" -/- name)

-- | Amend a package path if it doesn't conform to a typical pattern.
setPath :: Package -> FilePath -> Package
setPath pkg path = pkg { pkgPath = path }

-- | Target prefix to prepend to executable names.
crossPrefix :: Stage -> Action String
crossPrefix st = do
    cross <- crossStage st
    -- NB: If you modify this then it needs to align with CrossCompilePrefix in configure.ac
    targetPlatform <- setting TargetPlatformFull
    return $ if cross then targetPlatform ++ "-" else ""

-- | Given a 'Context', compute the name of the program that is built in it
-- assuming that the corresponding package's type is 'Program'. For example, GHC
-- built in 'Stage0' is called @ghc-stage1@. If the given package is a
-- 'Library', the function simply returns its name.
programName :: Context -> Action String
programName Context {..} = do
    prefix <- crossPrefix stage
    -- TODO: Can we extract this information from Cabal files?
    return $ prefix ++ programBasename package

programBasename :: Package -> String
programBasename package
      | package == ghc          = "ghc"
      | package == ghciWrapper  = "ghci" -- See Note [Hadrian's ghci-wrapper package]
      | package == hpcBin       = "hpc"
      | package == cabalInstallBin = "cabal"
      | otherwise               = pkgName package

-- | The 'FilePath' to a program executable in a given 'Context'.
programPath :: Context -> Action FilePath
programPath context@Context {..} = do
    name <- programName context
    path <- stageBinPath stage
    return $ path -/- name <.> exe

-- TODO: Move @timeout@ to the @util@ directory and build in a more standard
-- location like other programs used only by the testsuite.
timeoutPath :: FilePath
timeoutPath = "testsuite/timeout/install-inplace/bin/timeout" <.> exe

-- TODO: Can we extract this information from Cabal files?
-- | Some program packages should not be linked with Haskell main function.
nonHsMainPackage :: Package -> Bool
nonHsMainPackage = (`elem` [hp2ps, unlit, ghciWrapper])


{-
Note [Hadrian's ghci-wrapper package]
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
On Linux platforms the `ghci` executable is a shell-script wrapper produced
by the binary distribution `install` rule. However, this approach is not
viable work on Windows platforms, where binary distributions are usable
directly after unzipping, without any need for the user to run `make install`.

Moreover, Windows has rather special requirements regarding console setup and
teardown. Consequently on Windows ghci.exe is a purpose-built executable, the
C source of which is found in driver/ghci. Getting Hadrian to build this via
Cabal requires a few headstands:

 - Hadrian generally assumes that the name of the executable produced by a
   'Program' package is the same as the package name. However, this is not
   the case here: we name the package `ghci-wrapper` to avoid conflicting
   with the `ghci` library yet we want the final executable to be named
   `ghci.exe`. We accomplish this by overriding 'Packages.programName'.

 - The executable requires a few C sources (which live in `driver/utils`) in
   addition to the main ghci.c. Ideally these would be built independently as
   a static library which could then be linked into the executable;
   unfortunately Cabal doesn't support this. We instead add the sources to
   the C-Sources list in the Cabal file.

 - Unfortunately, Cabal/Hadrian's handling of C-sources appears to fall on
   its face when a relative path is used (e.g. `../cwrapper.c`). Consequently
   we copy the files into `driver/ghci` in the configure script.
-}
