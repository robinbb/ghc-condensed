module Print031 where

import Data.Maybe (Maybe)
import Data.Bool (Bool(False))
import Data.Function (const)
import Data.Int (Int)
import Text.Show (Show)

newtype MkT2 a = MkT2 [Maybe a] deriving Show
data Phantom a = Phantom Int deriving Show

f :: t (Phantom a) -> Bool
f x = const False x -- const just to bring x into scope