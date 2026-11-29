
module Foo where


import Data.Maybe (Maybe(Just))
import Prelude (seq)

f x = x `seq` [Just x, Just x]
