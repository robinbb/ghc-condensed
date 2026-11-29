-- | Test that withFileBlocking does not annotate exceptions of inner computations.

import Data.Function (($))
import Control.Monad (MonadFail(fail))
import System.IO
import GHC.IO.Handle.FD

main :: IO ()
main =
  withFileBlocking "test.txt" WriteMode $ \_ ->
    fail "test"
