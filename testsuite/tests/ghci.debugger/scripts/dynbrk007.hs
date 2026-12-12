import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.Maybe (Maybe)
import Control.Monad (Monad(return))
import Data.Int (Int)
f :: Maybe Int
f = do
   i <- return 1
   _ <- return 2
   _ <- return 3
   return i