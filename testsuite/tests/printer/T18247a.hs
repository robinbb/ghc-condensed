{-# LANGUAGE PatternSynonyms #-}
module T18247a where

import Control.Monad ()
import qualified Data.Sequence as Seq ()
import T18247b
    ( T,
      Nat(Z, S),
      Showable(..),
      Type,
      data ExNumPat,
      data Head,
      data Single,
      data Pair,
      data One,
      data Succ,
      data (:>),
      data (:<),
      data Empty,
      data Int,
      data Arrow,
      data P )
