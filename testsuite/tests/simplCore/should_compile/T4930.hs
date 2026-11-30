module T4930 where

import Prelude (fromInteger)

import Data.Ord (Ord((<)))
import Data.Int (Int)
import Prelude (Num((+)), seq)

foo :: Int -> Int
foo n = (if n < 5 then foo n else n+2)
        `seq` n+5
