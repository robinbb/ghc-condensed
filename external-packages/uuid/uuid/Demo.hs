
-- timing demo

import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.List (concat, map)
import Data.Maybe (Maybe, maybe)
import Data.Bool (Bool(False), not, (&&))
import Data.Function (($), (.))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (fromIntegral)
import Data.UUID
import System.Random

newUUID :: IO UUID
newUUID = randomIO

count = 300000

main = sequence_ $ replicate count $ do
         x <- newUUID
         y <- newUUID
         seq (x == y) $ return ()
