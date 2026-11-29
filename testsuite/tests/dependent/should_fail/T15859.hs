{-# Language TypeApplications   #-}
{-# Language LiberalTypeSynonyms #-}

module T15859 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

a = (undefined :: forall k -> k -> Type) @Int

