module OverloadedRecFlds10_C (F(..)) where

import Prelude

import OverloadedRecFlds10_A

data instance F Char = MkFChar { foo :: Char }
