import Control.Monad ((>>=))
import Prelude (fromInteger)
import Text.Read (read)
import System.IO (getLine, print)
import Prelude (Num((-)))
import Data.Int

main = do
  input <- getLine
  print (read input - 3000000000 :: Int64)
