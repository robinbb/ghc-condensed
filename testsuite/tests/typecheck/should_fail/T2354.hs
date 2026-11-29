module T2354(test) where 
 
import Prelude  -- prelude-imports: no dump; list the names by hand

class AsInt a where 
  {-# NOINLINE toInt #-} 
  toInt   :: a -> Int 
  {-# NOINLINE fromInt #-} 
  fromInt :: Int -> a 
