{-# LANGUAGE PatternSynonyms #-}
module T16326_Fail3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern Nil :: forall a -> [a]
pattern Nil <- undefined
