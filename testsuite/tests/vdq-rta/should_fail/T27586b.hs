{-# LANGUAGE GADTs, RequiredTypeArguments, PatternSynonyms #-}

module T27586b where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a where
  MkT :: forall a -> T a

pattern P x = MkT x
