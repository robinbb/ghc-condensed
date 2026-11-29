import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $ do
        fails $ cabal "v2-run" ["--ghc-options=-Wall -Werror", "--enable-documentation"]
