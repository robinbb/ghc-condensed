{-# LANGUAGE PartialTypeSignatures #-}
module WildcardInInstanceHead where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Foo k where
  bar :: k

instance Foo _ where
  bar = 3
