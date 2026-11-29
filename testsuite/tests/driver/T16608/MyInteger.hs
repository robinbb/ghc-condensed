module MyInteger
  ( MyInteger (MyInteger)
  , ToMyInteger (toMyInteger)
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype MyInteger = MyInteger Integer

class ToMyInteger a where
  toMyInteger :: a -> MyInteger

instance ToMyInteger Integer where
  toMyInteger = MyInteger {- . succ -}
