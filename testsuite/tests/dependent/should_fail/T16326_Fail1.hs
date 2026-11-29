module T16326_Fail1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

id1 :: forall a -> a -> a
id1 _ x = x

type Foo = forall a -> a -> a
id2 :: Foo
id2 _ x = x
