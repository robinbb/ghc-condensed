-- | Test that withFile does not annotate exceptions of inner computations.

import Data.Function (($))
import Control.Monad (MonadFail(fail))
import System.IO

main :: IO ()
main =
  withFile "test.txt" WriteMode $ \_ ->
    fail "test"
