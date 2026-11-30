
import Prelude (fromRational)
import Data.Enum (Enum(succ))
import System.IO (IO, print)
import Prelude (Double)
main :: IO ()
main = print (succ (1.0e20 :: Double))
