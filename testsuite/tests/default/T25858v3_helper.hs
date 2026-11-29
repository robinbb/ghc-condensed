{-# LANGUAGE NamedDefaults #-}

module T25858v3_helper (
    default Show,
    Foo(..),
  ) where

import Text.Read (Read)
import Text.Show (Show(show))

data Foo = Foo deriving (Read)
instance Show Foo where
  show _ = "Foo"

default Show (Foo)
