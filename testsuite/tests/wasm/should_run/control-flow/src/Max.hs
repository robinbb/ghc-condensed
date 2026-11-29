module Max where

import Prelude  -- prelude-imports: no dump; list the names by hand

delta :: Int -> Int -> Int
delta m n =
  let (large, small) = if m > n then (m, n) else (n, m)
  in  large - small
