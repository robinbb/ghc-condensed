import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((*)), (^))
import Numeric.Natural

main :: IO ()
main = do
   print $ (0xFFFFFFFF0 * 0xFFFFFFFF0 :: Natural)
   print $ (2 :: Natural) ^ (190 :: Int)
