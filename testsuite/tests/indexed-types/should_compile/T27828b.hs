{-# LANGUAGE TypeFamilies, AllowAmbiguousTypes #-}

module T27828b where

import Prelude (fromInteger)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False, True))
import Data.Int (Int)
import Prelude (error, type (~))

type family IsJust (m :: Maybe k) :: Bool where
  IsJust ('Just x) = 'True
  IsJust 'Nothing  = 'False

f :: forall k (m :: Maybe k). (IsJust m ~ 'True) => Int -> Int
f = error "urk"

g _ = f 3   -- Triggered checkValidSubst error in `instantiateFunDepEqns`o
