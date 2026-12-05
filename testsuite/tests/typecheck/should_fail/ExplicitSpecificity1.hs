{-# LANGUAGE TypeApplications #-}

module ExplicitSpecificity1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: forall {a}. a -> a
foo x = x

bar :: ()
bar = let _x = foo @Int 42
      in ()
