{-# LANGUAGE TypeApplications #-}

module ExplicitSpecificity7 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type Foo :: forall a {b}. a -> b -> b
type Foo x y = y

type Bar = Foo @Bool @Int True 42
