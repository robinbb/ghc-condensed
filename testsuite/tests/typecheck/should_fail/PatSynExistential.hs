{-# language PatternSynonyms #-}

module PatSynExistential where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern P :: () => forall x. x -> Maybe x
pattern P <- _
