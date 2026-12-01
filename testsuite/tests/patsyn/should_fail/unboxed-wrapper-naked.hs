{-# LANGUAGE PatternSynonyms, MagicHash #-}
module ShouldFail where

pattern P1 = 42#

x = P1
