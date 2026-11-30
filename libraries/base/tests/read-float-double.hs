-- Test edge cases fixed in
-- https://gitlab.haskell.org/ghc/ghc/-/merge_requests/10933

import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.Function (($))
import Data.Bounded (Bounded(maxBound, minBound))
import Data.Int (Int)
import Data.String (String)
import Data.Semigroup (Semigroup((<>)))
import Text.Read (read)
import Text.Show (Show(show))
import System.IO (IO, print)
import Prelude (Double, Float, Integral(toInteger), Num((-)))
main :: IO ()
main = do
  let
    lo = toInteger (minBound :: Int)
    hi = toInteger (maxBound :: Int)
    readDouble = read :: String -> Double
    readFloat = read :: String -> Float

  print $ readDouble ("1e" <> show lo)
  print $ readDouble ("1e" <> show (lo - 1))
  print $ readDouble ("0.01e" <> show lo)
  print $ readDouble ("10e" <> show hi)

  print $ readFloat ("1e" <> show lo)
  print $ readFloat ("1e" <> show (lo - 1))
  print $ readFloat ("0.01e" <> show lo)
  print $ readFloat ("10e" <> show hi)
