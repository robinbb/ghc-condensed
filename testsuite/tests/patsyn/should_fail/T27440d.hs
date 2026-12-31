{-# LANGUAGE PatternSynonyms, TypeAbstractions #-}
module T27440d where

import Prelude

data S = forall a. Show a => MkS a

pattern P :: Show a => a -> S
pattern P x = MkS @_a x
