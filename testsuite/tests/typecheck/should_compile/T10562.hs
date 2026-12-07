{-# LANGUAGE GADTs, TypeFamilies #-}
module T10562 where

import Data.Eq (Eq((==)))
import Data.Ord (Ord(compare))
import Prelude (error)

type family Flip a

data QueryRep qtyp a where
    QAtom :: a -> QueryRep () a
    QOp   :: QueryRep (Flip qtyp) a -> QueryRep qtyp a

instance Eq (QueryRep qtyp a) where
  (==) = error "urk"

instance (Ord a) => Ord (QueryRep qtyp a) where
  compare (QOp a) (QOp b) = a `compare` b
  compare _ _ = error "compare: unexpected arguments"
