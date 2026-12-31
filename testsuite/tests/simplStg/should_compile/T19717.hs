
module Foo where


import Prelude

f x = x `seq` [Just x, Just x]
