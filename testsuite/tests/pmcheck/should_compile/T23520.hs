module T23520 where

import Prelude

data T = T1 { x :: Bool } | T2

f a = a { x = False }
