module B (f, g, h) where

import Prelude (fromInteger)

import Prelude (Integral(div), Num((+)))

import A
 
g x = f x + 1

h x = x `div` 2
