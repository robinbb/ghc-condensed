module T9323 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))

broken :: [Int]
broken = ()

ambiguous :: a -> String
ambiguous _ = show 0
