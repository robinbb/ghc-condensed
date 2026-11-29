{-# LANGUAGE GADTs #-}
{-# LANGUAGE TypeFamilies #-}
module T15138 where

import Data.Either (Either)
import Data.Char (Char)

data family Sn a
newtype instance Sn (Either a b) where
  SnC :: forall b a. Char -> Sn (Either a b)
