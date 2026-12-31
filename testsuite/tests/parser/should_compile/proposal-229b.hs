module Proposal229b ((~), (@), r) where

import Prelude

(~) :: a -> b -> (a, b)
x ~ y = (x, y)

(@) :: a -> b -> (a, b)
x @ y = (x, y)

r :: ((Bool, Bool), Bool)
r = True ~ False @ True
