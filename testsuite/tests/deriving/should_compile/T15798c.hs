{-# LANGUAGE GHC2021 #-}
{-# OPTIONS_GHC -Wmissing-deriving-strategies #-}

module T15798c () where

import Data.Eq (Eq)

data Foo a = Foo a
  deriving (Eq)
