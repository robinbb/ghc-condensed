{-# LANGUAGE GADTs, RequiredTypeArguments, PatternSynonyms, TypeAbstractions #-}
module T27440e where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a where
  MkT :: forall a -> T a

pattern P :: a -> T a
pattern P x = MkT @_a x
