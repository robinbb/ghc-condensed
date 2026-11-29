import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = do
    skipUnlessWindows
    cabalTest $ fails $ cabal "build" ["--enable-executable-dynamic", "--disable-shared"]
