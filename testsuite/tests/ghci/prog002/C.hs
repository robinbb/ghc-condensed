module C (module B, module C) where

import Prelude (fromInteger)

import Prelude (Integral(mod))

import B 

k x = x `mod` 11
