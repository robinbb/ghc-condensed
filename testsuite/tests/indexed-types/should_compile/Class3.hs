{-# LANGUAGE TypeFamilies #-}

module Class3 where

import Prelude (type (~))
import Prelude (error)

class C a where
  foo :: a -> a
  foo = error "foo: not implemented"
instance C ()

bar :: (a ~ ()) => a -> a
bar = foo

