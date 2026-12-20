{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE CPP #-}
module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Distribution.Backpack
import Distribution.Simple
import Distribution.Simple.BuildPaths
import Distribution.Simple.LocalBuildInfo
import Distribution.Simple.Setup
import Distribution.Simple.Utils
import Distribution.Types.LocalBuildInfo
import Distribution.Types.ModuleRenaming
import Distribution.Types.UnqualComponentName
import Distribution.Utils.Path (getSymbolicPath, makeSymbolicPath)
import Distribution.Verbosity

import System.Directory
import System.FilePath

main :: IO ()
main = defaultMainWithHooks simpleUserHooks
    { confHook = \args flags -> do
        lbi <- confHook simpleUserHooks args flags
#if MIN_VERSION_Cabal(3,17,0)
        generateScriptEnvModule lbi (mkVerbosity defaultVerbosityHandles (fromFlagOrDefault silent (configVerbosity flags)))
#else
        generateScriptEnvModule lbi (fromFlagOrDefault minBound (configVerbosity flags))
#endif
        pure lbi
    }

generateScriptEnvModule :: LocalBuildInfo -> Verbosity -> IO ()
generateScriptEnvModule lbi verbosity = do
    lbiPackageDbStack <- mapM canonicalizePackageDB (withPackageDB lbi)

    createDirectoryIfMissing True moduledir
    rewriteFileEx verbosity (moduledir </> "ScriptEnv0.hs") $ unlines
      [ "{-# LANGUAGE OverloadedStrings #-}"
      , ""
      , "{-# OPTIONS_GHC -Wno-orphans   #-}"
      , "module Test.Cabal.ScriptEnv0 where"
      , "import Prelude"
      , ""
      , "import Distribution.Simple"
      , "import Distribution.System (Platform(..), Arch(..), OS(..))"
      , "import Distribution.Types.ModuleRenaming"
      , "import Distribution.Simple.Program.Db"
      , "import Distribution.Backpack (OpenUnitId)"
#if !MIN_VERSION_Cabal(3,17,0)
      -- the shown compiler value's properties
      , "import Data.Map (fromList)"
#endif
      , "import Data.String (IsString(..))"
      , "import Distribution.Utils.Path"
      , ""
      , "lbiPackageDbStack :: PackageDBStackCWD"
      -- Rendered by hand: in the in-tree Cabal (3.16) `show` of a specific
      -- database names the SymbolicPath constructor, which is not exported;
      -- a string literal reaches makeSymbolicPath through the IsString
      -- instance below.
      , "lbiPackageDbStack = [" ++ intercalate ", " (map showPackageDB lbiPackageDbStack) ++ "]"
      , ""
      , "lbiPlatform :: Platform"
      , "lbiPlatform = " ++ show (hostPlatform lbi)
      , ""
      , "lbiCompiler :: Compiler"
      -- We added a new field to compiler so we need to be careful
      -- to make sure that it is always defined,
      -- even if the test suite is being built with an older Cabal
#if MIN_VERSION_Cabal(3,17,0)
      -- A compiler that reports its wired-in unit ids shows them through
      -- PackageName, whose constructor Cabal does not export, so the
      -- value is read back as lbiPackages is.
      , "lbiCompiler = read " ++ show (show (compiler lbi))
#elif MIN_VERSION_Cabal(3,15,0)
      , "lbiCompiler = " ++ show (compiler lbi)
#else
      , "lbiCompiler = " ++ init (show (compiler lbi)) ++ ", compilerWiredInUnitIds = Nothing}"
#endif
      , ""
      , "lbiPackages :: [(OpenUnitId, ModuleRenaming)]"
      , "lbiPackages = read " ++ show (show (cabalTestsPackages lbi))
      , ""
      , "lbiProgramDb :: ProgramDb"
      , "lbiProgramDb = read " ++ show (show (withPrograms lbi))
      , ""
      , "lbiWithSharedLib :: Bool"
      , "lbiWithSharedLib = " ++ show (withSharedLib lbi)
      , ""
      , "instance IsString (SymbolicPath from to) where"
      , "  fromString = makeSymbolicPath"
      ]
  where
    moduledir = libAutogenDir </> "Test" </> "Cabal"
    -- fixme: use component-specific folder
    libAutogenDir = getSymbolicPath (autogenPackageModulesDir lbi)

showPackageDB :: PackageDB -> String
showPackageDB (SpecificPackageDB path) = "SpecificPackageDB " ++ show (getSymbolicPath path)
showPackageDB db = show db

-- | Convert package database into absolute path, so that
-- if we change working directories in a subprocess we get the correct database.
canonicalizePackageDB :: PackageDB -> IO PackageDB
-- The in-tree Cabal (3.16) keeps a symbolic path here, where 3.12 had a
-- FilePath.
canonicalizePackageDB (SpecificPackageDB path)
    = fmap (SpecificPackageDB . makeSymbolicPath) (canonicalizePath (getSymbolicPath path))
canonicalizePackageDB x = return x

-- | Compute the set of @-package-id@ flags which would be passed when
-- building the public library.  Assumes that the public library is
-- non-Backpack.
cabalTestsPackages :: LocalBuildInfo -> [(OpenUnitId, ModuleRenaming)]
cabalTestsPackages lbi =
    case componentNameCLBIs lbi (CExeName (mkUnqualComponentName "test-runtime-deps")) of
        [clbi] -> -- [ (unUnitId $ unDefUnitId duid,rn) | (DefiniteUnitId duid, rn) <- componentIncludes clbi ]
                  componentIncludes clbi
        _ -> error "cabalTestsPackages"
