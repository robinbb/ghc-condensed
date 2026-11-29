
--Tests alpha-renaming in with extended type-synonyms

module ShouldCompile where

import Data.Bool (Bool(True))
import Prelude (undefined)

type Foo x = forall a. a -> x

foo :: Foo (Foo ())
-- foo :: forall a. a -> forall b. b -> ()
--  NOT   forall a. a -> a -> ()
foo x = undefined

baz = foo 'c' True
