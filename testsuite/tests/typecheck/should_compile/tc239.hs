{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
-- #1072

module ShouldCompile where

import Control.Monad (Monad(return))
import Text.Show (Show)
import Prelude (undefined)

import Tc239_Help

f1 :: Show a => WrapIO e a
f1 = return undefined

f2 :: Show a => WrapIO2 a
f2 = f1
