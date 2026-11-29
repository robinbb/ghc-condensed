module T9830a where

import Data.Eq (Eq)
import Data.Ord (Ord)
import Text.Read (Read)

infixr 6 :?:
data ADT a b = a :?: b deriving (Eq, Ord, Read)
