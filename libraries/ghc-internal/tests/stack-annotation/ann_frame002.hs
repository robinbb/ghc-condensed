

import GHC.Internal.Classes ((==))
import GHC.Internal.Base ((>>=), (>>))
import GHC.Internal.Control.Monad.Fail (fail)
import GHC.Internal.Num (fromInteger, negate)
import GHC.Internal.Real (fromRational)
import Data.Bool (otherwise)
import Data.Function (($))
import Data.Ord (Ord((<=)))
import Data.Int (Int)
import System.IO (IO, print, putStrLn)
import Prelude (Num((+), (-)))
import TestUtils

main :: IO ()
main = do
  foo baz
  bar

foo :: IO () -> IO ()
foo act = annotateCallStackIO $ do
  putStrLn "Start some work"
  act
  putStrLn "Finish some work"

baz :: IO ()
baz = annotateCallStackIO $ do
  print (fib 20)
  decodeAndPrintAnnotationFrames

bar :: IO ()
bar = annotateCallStackIO $ annotateStackStringIO "bar" $ do
  putStrLn "Some more work in bar"
  print (fib 21)
  decodeAndPrintAnnotationFrames

fib :: Int -> Int
fib n
  | n <= 1 = 1
  | otherwise = fib (n - 1) + fib (n - 2)
