{-# LANGUAGE PatternSynonyms #-}
module T12746A where

import Data.Int (Int)

pattern Foo :: Int
pattern Foo = 0x00000001
