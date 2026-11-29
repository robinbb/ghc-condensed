-- !!! simple example of deriving Enum
--
module ShouldSucceed where

import Data.Enum (Enum)

data Foo = Foo1 | Foo2 | Foo3 | Foo4 | Foo5 | Foo6 | Foo7 | Foo8
         deriving Enum
