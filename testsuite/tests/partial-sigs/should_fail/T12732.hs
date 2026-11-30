module T12732 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (break, (++))
import Data.Eq (Eq((==)))

(a ... b) xs
  | a == x
  , (l, _:r) <- break (== x) xs
  = l ++ [x]
