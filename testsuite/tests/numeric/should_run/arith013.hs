-- Test gcd

import Control.Monad ((>>))
import Prelude (fromInteger, negate)
import Data.List (reverse)
import Data.Bool ((||))
import Control.Monad (mapM_)
import Data.Eq (Eq((/=)))
import Data.Int (Int)
import Text.Show (Show)
import System.IO (IO, print)
import Prelude (Integer, Integral, gcd)
main :: IO ()
main = do
   test gcd ([                       -42, 0, 105             ] :: [Int])
   test gcd ([-12193263111263526900, -42, 0, 105, 1234567890 ] :: [Integer])


test :: (Show a, Integral a) => (a -> a -> a) -> [a] -> IO ()
test f xs = mapM_ print [ (a, b, f a b) | a <- xs, b <- reverse xs, a /= 0  || b /= 0 ]
