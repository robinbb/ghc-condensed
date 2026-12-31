{-# LANGUAGE StandaloneDeriving, TypeOperators #-}

module T5682 where

import Prelude


data a :+: b = Mk a b
data Foo = Bool :+: Bool

type X = True ':+: False


