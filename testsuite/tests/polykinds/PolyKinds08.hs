{-# OPTIONS_GHC -Wno-redundant-constraints #-}

module PolyKinds08 where


import Prelude

data U a = U

instance Functor U where
  fmap _ U = U

instance (Show a) => Show (U a) where
  show U = ""
