{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeFamilies #-}
module Tc251_Help where

import Data.Maybe (Maybe)

import Data.Kind (Type)

class Cls (a :: Type) where
    type Fam a :: Type
    type Fam a = Maybe a
