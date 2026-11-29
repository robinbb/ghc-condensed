module T9838 where

import Data.List ((++))
import Data.Bool (Bool)
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))

import T9838a

foo :: EqShow a => a -> String
foo x = show x ++ show (x == x)

bar :: F Int -> Bool
bar x = x