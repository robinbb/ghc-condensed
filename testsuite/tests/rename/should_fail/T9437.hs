{-# LANGUAGE RecordWildCards #-}

module T9437 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = Foo { x :: Int }

test :: Foo -> Foo
test foo = foo { .. }
