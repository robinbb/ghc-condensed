module DerivingTypeable where

import Prelude

import Data.Typeable

data Foo =
    Foo Int
  | Bar Char
  deriving Typeable
