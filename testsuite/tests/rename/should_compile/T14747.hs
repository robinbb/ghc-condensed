{-# LANGUAGE PatternSynonyms #-}

module T14747 where

import Prelude (fromInteger)

import T14747A

pattern T{x} = [x]

e = S { x = 42 }
