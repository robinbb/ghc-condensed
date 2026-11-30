module Test where
import Prelude (fromInteger)
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Prelude (Num((*)))
fact :: Int -> Int
fact n = if n==0 then 2 else (fact n) * n
