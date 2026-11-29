import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = setupAndCabalTest $
  withPackageDb $ do
    withDirectory "dep" $ setup_install []
    withDirectory "p" $ setup_build []
