module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Eq a => Foo a = Foo { x :: a }

foo :: Foo Int
foo = Foo { x = error "foo: x" }
