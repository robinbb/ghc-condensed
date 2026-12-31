{-# LANGUAGE PartialTypeSignatures #-}

module Foo where

import Prelude

class Foo x where
  foo :: x

bar :: (Foo (), _) => f ()
bar = pure foo

marie :: (Foo x, _) => f x
marie = pure foo

anne :: _ => f x
anne = pure foo
