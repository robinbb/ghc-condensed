-- !!! the ultra-notorious "nfib 30" does w/ Floats
--
module Main (main) where
import Control.Monad (fail, (>>=))
import Prelude (fromInteger)
import Data.Function (($))
import Data.Ord (Ord((<=)))
import Text.Read (read)
import System.IO (print)
import Prelude (Double, Num((+), (-)))
import System.Environment

main = do
        [arg] <- getArgs
        print $ nfib $ read arg

nfib :: Double -> Double
nfib n = if n <= 1 then 1 else nfib (n-1) + nfib (n-2) + 1

