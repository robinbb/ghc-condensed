{-# LANGUAGE OverloadedStrings #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.String (fromString)
import Distribution.Types.PackageName (PackageName, mkPackageName)
import Test.Cabal.Prelude
import Test.Cabal.Plan
import Data.Maybe (mapMaybe)

getRevisionFor :: PackageName -> InstallItem -> Maybe Revision
getRevisionFor pkgName (AConfiguredGlobal configuredGlobal)
  | configuredGlobalPackageName configuredGlobal == pkgName =
      Just $ configuredGlobalRevision configuredGlobal
getRevisionFor _ _ = Nothing

main = do
  skipIfWindows "Mysteriously hangs in CI"
  cabalTest $ recordMode DoNotRecord $ do
    let go = do
          cabal "build" ["--dry-run", "all"]
          withPlan $ do
            Just plan <- testPlan `fmap` getTestEnv
            let fooRev = case mapMaybe (getRevisionFor $ mkPackageName "foo") $ planInstallPlan plan of
                  [r] -> r
                  _ -> error "no unique revision for foo"
            let barRev = case mapMaybe (getRevisionFor $ mkPackageName "bar") $ planInstallPlan plan of
                  [r] -> r
                  _ -> error "no unique revision for bar"
            assertEqual "revision of package foo" fooRev $ Revision 0
            assertEqual "revision of package bar" barRev $ Revision 1337
    withRepo "repo" go
    cabal "clean" []
    withRemoteRepo "repo" $ do
      cabal "update" []
      go
