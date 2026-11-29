import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
import System.Exit (ExitCode (..))

main = cabalTest $ cabal "v2-haddock" []
