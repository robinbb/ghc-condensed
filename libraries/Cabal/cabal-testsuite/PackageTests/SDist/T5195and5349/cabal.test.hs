import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $ do
  tmpdir <- fmap testTmpDir getTestEnv
  void $ cabal' "v2-sdist" ["--list-only", "--output-directory", tmpdir]
  return ()
