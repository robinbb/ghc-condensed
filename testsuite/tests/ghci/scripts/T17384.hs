{-# LANGUAGE GADTs #-}
module T17384 where

import Data.Maybe (Maybe)
import Data.Bool (Bool)

import Data.Kind

data T :: Type -> Type where
  MkT :: T (Maybe Bool)
