{-# LANGUAGE FunctionalDependencies #-}
module SDL.Internal.Numbered
  ( FromNumber(..)
  , ToNumber(..)
  ) where

import Prelude (Integral)

class (Integral b) => FromNumber a b | a -> b where
  fromNumber :: b -> a

class (Integral b) => ToNumber a b | a -> b where
  toNumber :: a -> b
