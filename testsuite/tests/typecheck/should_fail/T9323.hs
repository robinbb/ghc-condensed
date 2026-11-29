module T9323 where

import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))

broken :: [Int]
broken = ()

ambiguous :: a -> String
ambiguous _ = show 0
