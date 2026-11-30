module T16615
where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Data.Eq (Eq((==)))
import Data.Enum (Enum(pred))
import Data.Int (Int)

f :: Int -> Bool
f i = if i == 0 then True else g (pred i)

g :: Int -> Bool
g i = if i == 0 then False else f (pred i)
