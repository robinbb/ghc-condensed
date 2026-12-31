
module Class3 where

import Prelude

class C a where
  foo :: a -> a
  foo = error "foo: not implemented"
instance C ()

bar :: (a ~ ()) => a -> a
bar = foo

