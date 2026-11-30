import Prelude (fromInteger)
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))
data T = C Int

unpick (C i) = i + 1

main = print (unpick (C{}))