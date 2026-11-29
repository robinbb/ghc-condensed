module T10999 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified Data.Set as Set

f :: _ => () -> _
f _ = Set.fromList undefined

g = map fst $ Set.toList $ f ()
