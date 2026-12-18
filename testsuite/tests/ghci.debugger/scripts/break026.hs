module Test where

import Prelude hiding (foldl)

foldl f z ys = go z ys
  where go c []     = c
        go c (x:xs) = go (f c x) xs
