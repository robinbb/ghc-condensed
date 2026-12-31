-- Test #1930: display of infix constructors
module Test where

import Prelude

data Foo = Foo1 Int 
         | Int `InfixCon` Bool