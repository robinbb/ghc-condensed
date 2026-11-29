{-# LANGUAGE ExistentialQuantification #-}

-- Illegal existential context on a newtype

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype Foo = forall a . Foo a

