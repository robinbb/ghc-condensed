
{-# OPTIONS_GHC -XLiberalTypeSynonyms #-}

module ShouldCompile where

import Data.Int (Int)
import Prelude (undefined)

type T a b = a
type S m   = m ()

f :: S (T Int)
f = undefined

