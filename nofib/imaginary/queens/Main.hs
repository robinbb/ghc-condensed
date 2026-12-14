-- !!! count the number of solutions to the "n queens" problem.
-- (grabbed from LML dist)

import Data.Eq ((==))
import Control.Monad (fail, (>>=))
import Prelude (fromInteger)
import Data.List (length)
import Data.Bool (Bool(True), (&&))
import Data.Function (($))
import Data.Eq (Eq((/=)))
import Data.Int (Int)
import Text.Read (read)
import System.IO (print)
import Prelude (Num((+), (-)))
import System.Environment


main = do
        [arg] <- getArgs
        print $ nsoln $ read arg

nsoln nq = length (gen nq)
 where
    safe :: Int -> Int -> [Int] -> Bool
    safe _ _ []    = True
    safe x d (q:l) = x /= q && x /= q+d && x /= q-d && safe x (d+1) l

    gen :: Int -> [[Int]]
    gen 0 = [[]]
    gen n = [ (q:b) | b <- gen (n-1), q <- [1..nq], safe q 1 b]
