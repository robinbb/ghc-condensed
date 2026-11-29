import Prelude  -- prelude-imports: no dump; list the names by hand
import           Control.Monad
import           Distribution.PackageDescription
import           Distribution.Simple
import qualified Distribution.Simple as DS
import           Distribution.Simple.Setup

main :: IO ()
main = DS.defaultMainWithHooks DS.simpleUserHooks
