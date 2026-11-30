
module T1 where



import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Char (Char)
import Data.Int (Int)
import Text.Show (Show)

g :: Int -> Char

g _ = 'a'



f :: Int -> Show Int => ()
f = g
