
--Tests alpha-renaming in with extended type-synonyms

module ShouldCompile where

import Prelude

type Foo x = forall a. a -> x

foo :: Foo (Foo ())
-- foo :: forall a. a -> forall b. b -> ()
--  NOT   forall a. a -> a -> ()
foo _ = undefined

baz = foo 'c' True
