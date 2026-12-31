{-# LANGUAGE UndecidableInstances #-}

module T22891 where

import Prelude

class Foo f

class Foo f => Bar f g

instance Bar f f => Bar f (h k)
