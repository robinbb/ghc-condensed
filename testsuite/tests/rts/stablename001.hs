import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import System.IO (print)
import Prelude (Integer, seq)
import System.Mem.StableName
import System.Mem

-- Test that we get the same StableName even after a GC.  This is easy
-- to get wrong, by not following indirections properly.

main = do
  let x = [1..10] :: [Integer]
  seq x (return ())
  n1 <- makeStableName x
  performGC
  n2 <- makeStableName x
  print (n1 == n2)
