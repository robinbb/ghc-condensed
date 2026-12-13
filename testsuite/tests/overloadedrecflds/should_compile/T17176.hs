{-# LANGUAGE PatternSynonyms #-}
module T17176 (Foo(..), data Woz, foo, woo) where

import Prelude (fromInteger)
import Prelude (error)

import Data.Int (Int)

data Foo =
    Bar    { bar :: Int }
  | BadBaz { baz :: Int }

pattern Baz :: Int -> Foo
pattern Baz{baz} = BadBaz baz

pattern Woz :: Int -> Foo
pattern Woz{baz} = Baz{baz=baz}

foo = Baz { baz = 42 }
woo (Woz{baz=z}) = z
woo _ = error "woo: unexpected argument"
