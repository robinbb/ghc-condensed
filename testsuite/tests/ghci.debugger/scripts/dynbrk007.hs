import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.Maybe (Maybe)
import Control.Monad (Monad(return))
import Data.Int (Int)
f :: Maybe Int
f = do
   i <- return 1
   j <- return 2
   k <- return 3
   return i