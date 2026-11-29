module DerivingTypeable where

import Data.Char (Char)
import Data.Int (Int)

import Data.Typeable

data Foo =
    Foo Int
  | Bar Char
  deriving Typeable
