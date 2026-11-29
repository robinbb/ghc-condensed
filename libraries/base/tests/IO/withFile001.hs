-- | Test that withFile does report file not found exceptions.

import Data.Function (($))
import Control.Monad (Monad((>>)))
import Control.Applicative (Applicative(pure))
import System.IO

main :: IO ()
main =
  withFile "test.txt" ReadMode $ \h ->
    hGetContents' h >> pure ()
