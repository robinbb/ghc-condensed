module ShouldCompile where

import Prelude (error)

-- should *not* produce an error about non-exhaustive patterns: the
-- second list is matched lazily, by a binding in the equation's where

lazyZip:: [a] -> [b] -> [(a, b)]
lazyZip []     _   = []
lazyZip (x:xs) yys = (x, y):lazyZip xs ys
  where (y, ys) = case yys of { y':ys' -> (y', ys'); _ -> error "lazyZip: unexpected value" }
