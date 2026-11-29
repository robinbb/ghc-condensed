{-# LANGUAGE TypeFamilies #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F a

foo :: p a -> p a
foo x = x

bar = foo (undefined :: F ())

