module T23520 where

import Data.Bool (Bool(False))

data T = T1 { x :: Bool } | T2

f a = a { x = False }
