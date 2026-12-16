{-# LANGUAGE TypeFamilies #-}
-- Inference failed under NoMonoLocalBinds (#11948 comment:2); a local binding
-- is never generalised here, so the module is accepted.

module T11948 where

import Prelude (error)

type family F b

newtype Foo r = Foo r

type instance F (Foo r) = Foo (F r)

class Bar a b where
  bar :: a -> b
  bar = error "bar: not implemented"

instance (Bar a b) => Bar (Foo a) (Foo b)

bug :: forall zq. (Bar (Foo (F zq)) (Foo zq))
               => Foo (F zq) -> Foo zq
bug sk = let x = bar sk :: Foo zq
         in x
