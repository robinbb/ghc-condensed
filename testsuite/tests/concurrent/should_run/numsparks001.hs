
import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.List (length)
import Control.Monad (Monad((>>=)))
import System.IO (print)
import GHC.Conc

main = do
  let x = length [1..100]
  numSparks >>= print
  x `par` numSparks >>= print
  x `par` numSparks >>= print
  x `par` numSparks >>= print
  x `par` numSparks >>= print

