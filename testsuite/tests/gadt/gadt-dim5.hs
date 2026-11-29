{-# LANGUAGE GADTs #-}

module ShouldSucceed2 where 

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a where 
  C :: Int -> T Int 
  D :: Bool -> T Bool 


foo :: T a -> a 
foo (C x) = x + 1 
foo (D x) = True 

