{-# LANGUAGE TypeFamilies #-}
module OverloadedRecFlds10_C (F(..)) where

import Data.Char (Char)

import OverloadedRecFlds10_A

data instance F Char = MkFChar { foo :: Char }
