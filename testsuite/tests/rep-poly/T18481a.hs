{-# LANGUAGE UnliftedDatatypes, TypeApplications #-}

module T18481a where

import Prelude (fromInteger)

import Data.Bool (Bool)
import Data.Int (Int)

import GHC.Types( Levity(..), RuntimeRep(..), TYPE )

type T :: TYPE (BoxedRep r) -> TYPE (BoxedRep r)
data T a = MkT Int

f :: T Bool
f = MkT @Lifted @Bool 42
