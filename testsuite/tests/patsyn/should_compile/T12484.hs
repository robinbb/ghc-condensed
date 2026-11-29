{-# OPTIONS_GHC -Wmissing-pattern-synonym-signatures #-}
{-# LANGUAGE PatternSynonyms #-}

module T12484 where

import Data.Bool (Bool(True))

pattern RP x = (x, True)

