module T17384 where

import Prelude

import Data.Kind

data T :: Type -> Type where
  MkT :: T (Maybe Bool)
