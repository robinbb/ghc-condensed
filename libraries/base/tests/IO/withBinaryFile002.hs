-- | Test that withBinaryFile does not annotate exceptions of inner computations.

import Data.Function (($))
import Control.Monad (MonadFail(fail))
import System.IO

main :: IO ()
main =
  withBinaryFile "test.bin" WriteMode $ \_ ->
    fail "test"
