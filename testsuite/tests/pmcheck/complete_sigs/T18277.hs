{-# OPTIONS_GHC -fforce-recomp #-}
{-# LANGUAGE PatternSynonyms #-}

module Lib where

import Prelude

type List = []

pattern DefinitelyAString :: String -> String
pattern DefinitelyAString x = x

f :: String -> String
f (DefinitelyAString x) = x
