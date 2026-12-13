
module Main (main, FMList(..)) where

import Data.Eq ((==))
import Prelude (fromInteger)
import Data.Function (const, id, ($))
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((-)), undefined)
newtype FMList = FM {unFM :: forall m. m -> m}

main = print (delete 2000 (FM id) :: Int)

delete 0 _ = 0
delete n (FM a) = a $ delete (n-1) $ FM $ \g -> a (const g) undefined
