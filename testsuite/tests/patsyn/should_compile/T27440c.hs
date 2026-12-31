{-# LANGUAGE PatternSynonyms, TypeAbstractions #-}
module T27440c where

import Prelude

data S = forall a. Show a => MkS a

pattern P :: () => Show a => a -> S
pattern P x = MkS @_ x
