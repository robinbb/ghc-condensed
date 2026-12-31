module T9830a where

import Prelude

infixr 6 :?:
data ADT a b = a :?: b deriving (Eq, Ord, Read)
