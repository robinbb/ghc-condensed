{-# LANGUAGE OrPatterns #-}
{-# LANGUAGE TypeAbstractions #-}

module Or3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f x = case x of
  (Left a; Right (a,b)) -> a

g x = case x of
  (_; (x; _)) -> x

h x = case x of
  (Just @y 3; Nothing) -> 2
