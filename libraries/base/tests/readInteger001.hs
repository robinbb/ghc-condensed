
import Control.Monad ((>>))
import Data.String (String)
import Text.Read (reads)
import System.IO (IO, print)
import Prelude (Integer)
main :: IO ()
main = do f "100e12"
          f "00123.456"

f :: String -> IO ()
f str = print (reads str :: [(Integer, String)])
