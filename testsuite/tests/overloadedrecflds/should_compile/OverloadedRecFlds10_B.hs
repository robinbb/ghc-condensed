{-# LANGUAGE TypeFamilies #-}
module OverloadedRecFlds10_B (F(..)) where

import Data.Bool (Bool)
import Data.Int (Int)

import OverloadedRecFlds10_A hiding (foo)

data instance F Bool = MkFBool { foo :: Int }
