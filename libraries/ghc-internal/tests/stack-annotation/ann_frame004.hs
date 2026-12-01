
import GHC.Internal.Classes ((==))
import GHC.Internal.Num (fromInteger)
import Data.Bool (otherwise)
import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Ord (Ord((<=)))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((+), (-)))
import Control.Monad
import Control.Exception
import TestUtils

main :: IO ()
main = do
  bar `catch` \ (_ :: ErrorCall) -> pure ()

bar :: IO ()
bar = annotateCallStackIO $ annotateStackStringIO "bar" $ do
  print (annotateCallStack $ fib 21)

fib :: Int -> Int
fib n
  | n <= 1 = 1
  | n == 8 = unsafePerformIO $ do
      decodeAndPrintAnnotationFrames
      throw $ ErrorCall "Random cut-off to force an error"
  | otherwise = annotateCallStack (fib (n - 1)) + fib (n - 2)
