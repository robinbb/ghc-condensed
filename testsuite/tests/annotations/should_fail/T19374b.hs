module T19347b where

import Prelude  -- prelude-imports: no dump; list the names by hand

(%%) :: [a] -> [a] -> [a]
(%%) = (++)
{-# ANN (T19347b.%%) "This is an annotation" #-}
