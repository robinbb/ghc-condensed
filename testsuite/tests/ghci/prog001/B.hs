module B (module B, module C) where

import Prelude (fromInteger)

import Prelude (Integral(mod))

import C 

k x = x `mod` 11
