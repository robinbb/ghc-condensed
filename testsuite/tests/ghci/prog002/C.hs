module C (module B, module C) where

import Prelude

import B 

k x = x `mod` 11
