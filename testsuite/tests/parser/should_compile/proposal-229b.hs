module Proposal229b ((~), (@), r) where

import Data.Bool (Bool(False, True))

(~) :: a -> b -> (a, b)
x ~ y = (x, y)

(@) :: a -> b -> (a, b)
x @ y = (x, y)

r :: ((Bool, Bool), Bool)
r = True ~ False @ True
