module T0072 where
import Prelude  -- prelude-imports: no dump; list the names by hand
{-# RULES
"map/empty" forall (f :: a -> _). map f [] = []
  #-}

