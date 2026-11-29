-- Test #1930: display of infix constructors
module Test where

import Data.Bool (Bool)
import Data.Int (Int)

data Foo = Foo1 Int 
         | Int `InfixCon` Bool