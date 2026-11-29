{-# LANGUAGE GADTs #-}

module ShouldCompile where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a where 
  C :: Int -> T Int 
  D :: Bool -> T Bool 

foo :: T a -> a 
foo (C x) = x 
foo (D x) = x 
