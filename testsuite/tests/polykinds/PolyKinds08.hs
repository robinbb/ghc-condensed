{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

module PolyKinds08 where


import Data.Functor (Functor(fmap))
import Text.Show (Show(show))

data U a = U

instance Functor U where
  fmap f U = U

instance (Show a) => Show (U a) where
  show U = ""
