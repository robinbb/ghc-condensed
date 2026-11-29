module Tagged where

import Data.Eq (Eq)

newtype Tagged s b = Tagged b deriving Eq
