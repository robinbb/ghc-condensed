{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
{-# LANGUAGE FunctionalDependencies #-}

module T6134 where

import Data.Int (Int)
import Prelude (undefined)

class C a b | a -> b 

f :: C Int b => Int -> Int
f = undefined
