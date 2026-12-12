{-# LANGUAGE UnliftedDatatypes, UnliftedNewtypes, MagicHash #-}
module T21519a where

import Prelude (fromInteger)

import GHC.Exts

type T :: UnliftedType
data T = MkT Int
MkT _ = MkT 10           -- (1)

f _ = let MkT _ = MkT 10 in True

newtype T2 = MkT2 Int#
MkT2 _ = MkT2 10#        -- (2)

g _ = let MkT2 _ = MkT2 10# in True
