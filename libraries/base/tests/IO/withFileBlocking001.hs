-- | Test that withFileBlocking does report file not found exceptions.

import Data.Function (($))
import Control.Monad (Monad((>>)))
import Control.Applicative (Applicative(pure))
import System.IO
import GHC.IO.Handle.FD

-- | Test that withFileBlocking does report file not found exceptions.
main :: IO ()
main =
  withFileBlocking "test.txt" ReadMode $ \h ->
    hGetContents' h >> pure ()
