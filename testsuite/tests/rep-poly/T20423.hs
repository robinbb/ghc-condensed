{-# LANGUAGE MagicHash,
             UnliftedDatatypes, PatternSynonyms #-}

module T20423 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

type LPInt :: forall (l :: Levity) -> TYPE (BoxedRep l)
data LPInt l = MkI Int#

pattern MkIPS :: Int# -> LPInt lev
pattern MkIPS n = MkI n
